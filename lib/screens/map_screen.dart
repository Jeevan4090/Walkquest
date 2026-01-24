import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  MapScreen({super.key});

  @override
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
      "center": LatLng(17.983539, 79.532701),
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
        ],
      ),
    );
  }
}
