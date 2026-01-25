import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/zone.dart';
import '../services/zone_service.dart';
import '../services/live_zone_service.dart';
import '../services/user_service.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Location location = Location();
  final Distance distance = Distance();

  LatLng? lastLocation;
  DateTime? lastLocationTime;

  Map<String, DateTime> zoneEntryTimes = {};
  Map<String, int> zoneLastCapturedAt = {};

  static const double MAX_SPEED = 10; // meters/sec (~36 km/h)
  static const int MIN_STAY_SECONDS = 10;
  static const int ZONE_COOLDOWN_SECONDS = 60;

  LatLng? userLocation;
  String? currentZoneId;

  List<Zone> zones = [];
  Map<String, String> liveZoneOwners = {}; // zoneId -> ownerUid

  bool permissionGranted = false;

  final ZoneService zoneService = ZoneService();
  final LiveZoneService liveZoneService = LiveZoneService();
  final UserService userService = UserService();

  @override
  void initState() {
    super.initState();
    requestPermission();
    loadZones();
    listenToLiveZones();
  }


  void loadZones() {
    zoneService.getZones().listen((zoneList) {
      setState(() {
        zones = zoneList;
      });
    });
  }

  void listenToLiveZones() {
    liveZoneService.listenToAllZones().listen((event) {
      if (event.snapshot.value == null) return;

      final data = Map<String, dynamic>.from(event.snapshot.value as Map);

      setState(() {
        liveZoneOwners =
            data.map((key, value) => MapEntry(key, value["owner"]));
      });
    });
  }

  void detectZoneEntry(LocationData loc) async {
    if (loc.latitude == null || loc.longitude == null) return;

    // Ignore mock locations (Android)
    if (loc.isMock == true) {
      print("Mock location detected");
      return;
    }

    // Ignore bad GPS accuracy
    if (loc.accuracy != null && loc.accuracy! > 50) {
      print("Poor GPS accuracy");
      return;
    }

    final newLocation = LatLng(loc.latitude!, loc.longitude!);

    // Teleport detection
    if (!isMovementValid(newLocation)) {
      print("Movement too fast - spoof suspected");
      return;
    }

    userLocation = newLocation;

    for (var zone in zones) {
      final LatLng center = LatLng(zone.lat, zone.lng);
      final double radius = zone.radius;
      final String zoneId = zone.id;

      double d = distance.as(
        LengthUnit.Meter,
        userLocation!,
        center,
      );

      if (d <= radius) {
        // User inside zone

        // Must stay long enough
        if (!hasStayedLongEnough(zoneId)) {
          print("Stay longer inside zone");
          return;
        }

        // Cooldown active
        if (!isCooldownOver(zoneId)) {
          print("Zone cooldown active");
          return;
        }

        final uid = FirebaseAuth.instance.currentUser!.uid;
        final oldOwner = liveZoneOwners[zoneId];

        // Prevent self recapture
        if (oldOwner == uid) {
          return;
        }

        // Capture zone
        await liveZoneService.captureZoneWithSync(zoneId: zoneId, newOwner: uid);

        await userService.transferZoneOwnership(
          zoneId: zoneId,
          newOwner: uid,
          oldOwner: oldOwner,
        );

        zoneLastCapturedAt[zoneId] =
            DateTime.now().millisecondsSinceEpoch;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Captured: ${zone.name}!")),
        );

        print("ZONE CAPTURED: ${zone.name}");
        return;
      }
    }

    currentZoneId = null;
  }

  bool isMovementValid(LatLng newLocation) {
    if (lastLocation == null || lastLocationTime == null) {
      lastLocation = newLocation;
      lastLocationTime = DateTime.now();
      return true;
    }

    final now = DateTime.now();
    final seconds = now.difference(lastLocationTime!).inSeconds;
    if (seconds == 0) return false;

    final meters = distance.as(
      LengthUnit.Meter,
      lastLocation!,
      newLocation,
    );

    final speed = meters / seconds;

    lastLocation = newLocation;
    lastLocationTime = now;

    return speed <= MAX_SPEED;
  }

  bool hasStayedLongEnough(String zoneId) {
    final now = DateTime.now();

    if (!zoneEntryTimes.containsKey(zoneId)) {
      zoneEntryTimes[zoneId] = now;
      return false;
    }

    return now.difference(zoneEntryTimes[zoneId]!).inSeconds >= MIN_STAY_SECONDS;
  }

  bool isCooldownOver(String zoneId) {
    final now = DateTime.now().millisecondsSinceEpoch;

    if (!zoneLastCapturedAt.containsKey(zoneId)) return true;

    return (now - zoneLastCapturedAt[zoneId]!) >
        ZONE_COOLDOWN_SECONDS * 1000;
  }


  Future<void> requestPermission() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) serviceEnabled = await location.requestService();
    if (!serviceEnabled) return;

    PermissionStatus permissionStatus = await location.hasPermission();
    if (permissionStatus == PermissionStatus.denied) {
      permissionStatus = await location.requestPermission();
      if (permissionStatus != PermissionStatus.granted) return;
    }

    setState(() => permissionGranted = true);

    location.onLocationChanged.listen((loc) {
      detectZoneEntry(loc);
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Campus Map")),
      body: FlutterMap(
        options: MapOptions(
          initialCenter: LatLng(17.9839, 79.5304),
          initialZoom: 16,
        ),
        children: [
          TileLayer(
            urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
          ),
          CircleLayer(
            circles: zones.map((zone) {
              final owner = liveZoneOwners[zone.id];
              final myUid = FirebaseAuth.instance.currentUser?.uid;

              return CircleMarker(
                point: LatLng(zone.lat, zone.lng),
                radius: zone.radius,
                useRadiusInMeter: true,
                color: owner == myUid
                    ? Colors.green.withOpacity(0.4)
                    : Colors.blue.withOpacity(0.3),
                borderStrokeWidth: 2,
                borderColor: Colors.white,
              );
            }).toList(),
          ),

          MarkerLayer(
            markers: zones.map((zone) {
              return Marker(
                point: LatLng(zone.lat, zone.lng),
                width: 120,
                height: 40,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    zone.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          if (permissionGranted)
            CurrentLocationLayer(
              style: LocationMarkerStyle(
                marker: const DefaultLocationMarker(
                  child: Icon(Icons.navigation, color: Colors.white),
                ),
                markerSize: const Size(40, 40),
                markerDirection: MarkerDirection.heading,
              ),
            ),
        ],
      ),
    );
  }
}
