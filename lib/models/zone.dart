import 'package:cloud_firestore/cloud_firestore.dart';

class Zone {
  final String id;
  final String name;
  final double lat;
  final double lng;
  final double radius;

  Zone({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.radius,
  });

  factory Zone.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final center = data['center'];

    return Zone(
      id: doc.id,
      name: data['name'],
      lat: center['lat'],
      lng: center['lng'],
      radius: data['radius'].toDouble(),
    );
  }
}
