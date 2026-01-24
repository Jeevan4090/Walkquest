import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  final Location location = Location();
  final Distance distance = Distance();

  LatLng? userLocation;
  int? currentZoneId;

  Set<int> capturedZones = {};

  bool permissionGranted = false;

  @override

  void detectZoneEntry() {
    if (userLocation == null) return;

    for (var zone in zones) {
      final LatLng center = zone["center"];
      final double radius = zone["radius"];
      final int id = zone["id"];

      // Compute distance in meters
      double d = distance.as(
        LengthUnit.Meter,
        userLocation!,
        center,
      );

      if (d <= radius) {
        // ✅ User is inside this zone

        // Prevent repeated triggers
        if (currentZoneId != id) {
          currentZoneId = id;

          // Capture only once
          if (!capturedZones.contains(id)) {
            capturedZones.add(id);

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Captured: ${zone["name"]}!"),
                duration: const Duration(seconds: 2),
              ),
            );

            print("ZONE CAPTURED: ${zone["name"]}");
          }
        }
        return;
      }
    }

    // User is not inside any zone
    currentZoneId = null;
  }

  void initState() {
    super.initState();
    requestPermission();
    location.onLocationChanged.listen((loc) {
      if (loc.latitude == null || loc.longitude == null) return;

      userLocation = LatLng(loc.latitude!, loc.longitude!);

      detectZoneEntry();
    });

  }

  Future<void> requestPermission() async {
    bool serviceEnabled;
    PermissionStatus permissionStatus;

    // Check GPS enabled
    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) return;
    }

    // Check permission
    permissionStatus = await location.hasPermission();
    if (permissionStatus == PermissionStatus.denied) {
      permissionStatus = await location.requestPermission();
      if (permissionStatus != PermissionStatus.granted) return;
    }

    setState(() {
      permissionGranted = true;
    });

    // Start listening to GPS updates
    location.onLocationChanged.listen((loc) {
      if (loc.latitude == null || loc.longitude == null) return;

      userLocation = LatLng(loc.latitude!, loc.longitude!);

      detectZoneEntry();
    });
  }


  final List<Map<String, dynamic>> zones = [
    {
      "id": 1,
      "name": "Entry Gate / Ladies Hostel",
      "center": LatLng(17.987207, 79.532170),
      "radius": 175.0,
    },
    {
      "id": 2,
      "name": "Director Bungalow / Faculty Quarters",
      "center": LatLng(17.985875, 79.528468),
      "radius": 185.0,
    },
    {
      "id": 3,
      "name": "TS / Library / CSE Dept",
      "center": LatLng(17.984687, 79.530775),
      "radius": 85.0,
    },
    {
      "id": 4,
      "name": "Auditorium / SAC / LHC / ME",
      "center": LatLng(17.983334, 79.529402),
      "radius": 105.0,
    },
    {
      "id": 5,
      "name": "ECE / Maths / EE / Civil",
      "center": LatLng(17.983560, 79.532602),
      "radius": 110.0,
    },
    {
      "id": 6,
      "name": "1.8k & 1k hostel & mess",
      "center": LatLng(17.983151, 79.535104),
      "radius": 150.0,
    },
    {
      "id": 7,
      "name": "2nd year blocks - 1",
      "center": LatLng(17.980115, 79.529327),
      "radius": 110.0,
    },
    {
      "id": 8,
      "name": "2nd year blocks - 2",
      "center": LatLng(17.979354, 79.531413),
      "radius": 100.0,
    },
    {
      "id": 9,
      "name": "lawn tennis, dispensary",
      "center": LatLng(17.981799, 79.530872),
      "radius": 130.0,
    },
    {
      "id": 10,
      "name": "stadium",
      "center": LatLng(17.981018, 79.533409),
      "radius": 145.0,
    },
    {
      "id": 11,
      "name": "DASA Hostel & MME & BT",
      "center": LatLng(17.985589, 79.534482),
      "radius": 125.0,
    }
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Real Campus Map")),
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
              return CircleMarker(
                point: zone["center"],
                radius: zone["radius"],
                useRadiusInMeter: true,
                color: Colors.blue.withOpacity(0.3),
                borderStrokeWidth: 2,
                borderColor: Colors.white,
              );
            }).toList(),
          ),

          MarkerLayer(
            markers: zones.map((zone) {
              return Marker(
                point: zone["center"],
                width: 120,
                height: 40,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    zone["name"],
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
                  child: Icon(
                    Icons.navigation,
                    color: Colors.white,
                  ),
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
