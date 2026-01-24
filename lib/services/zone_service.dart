import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/zone.dart';

class ZoneService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Zone>> getZones() {
    return _db.collection("zones").snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Zone.fromFirestore(doc)).toList();
    });
  }
}
