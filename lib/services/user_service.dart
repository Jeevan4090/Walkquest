import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUser(String uid, String email) async {
    print("createUserIfNotExists uid=$uid");
    final doc = _db.collection("users").doc(uid);
    final snapshot = await doc.get();
    print("snapshot.exists = ${snapshot.exists}");
    if (!snapshot.exists) {
      print("User doc does NOT exist, creating...");
      await doc.set({
        "email": email,
        "xp": 0,
        "level": 1,
        "stepsToday": 0,
        "capturedZones": [],
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> updateAfterCapture(String uid, String zoneId) async {
    await FirebaseFirestore.instance.collection("users").doc(uid).update({
      "capturedZones": FieldValue.arrayUnion([zoneId]),
      "xp": FieldValue.increment(10),
    });
  }

  Future<void> transferZoneOwnership({
    required String zoneId,
    required String newOwner,
    String? oldOwner,
  }) async {
    final usersRef = _db.collection("users");

    // Add zone to new owner
    await usersRef.doc(newOwner).update({
      "capturedZones": FieldValue.arrayUnion([zoneId]),
      "xp": FieldValue.increment(10),
    });

    // Remove zone from old owner
    if (oldOwner != null && oldOwner != newOwner) {
      await usersRef.doc(oldOwner).update({
        "capturedZones": FieldValue.arrayRemove([zoneId]),
        "xp": FieldValue.increment(-5),
      });
    }
  }
}