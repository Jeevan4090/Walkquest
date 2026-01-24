import 'package:cloud_firestore/cloud_firestore.dart';

class UserMissionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> startMissionForUser(String uid, String missionId) async {
    await _db
        .collection("users")
        .doc(uid)
        .collection("missions")
        .doc(missionId)
        .set({
      "progress": 0,
      "completed": false,
    });
  }

  Future<void> updateProgress(
      String uid, String missionId, int increment) async {
    final ref = _db
        .collection("users")
        .doc(uid)
        .collection("missions")
        .doc(missionId);

    await ref.update({
      "progress": FieldValue.increment(increment),
    });
  }

  Future<void> completeMission(
      String uid, String missionId, int rewardXP) async {
    await _db
        .collection("users")
        .doc(uid)
        .collection("missions")
        .doc(missionId)
        .update({
      "completed": true,
    });

    await _db.collection("users").doc(uid).update({
      "xp": FieldValue.increment(rewardXP),
    });
  }
}
