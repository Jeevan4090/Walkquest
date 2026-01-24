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
}