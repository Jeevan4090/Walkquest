import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/mission.dart';

class MissionController {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<List<Mission>> getUserMissions() {
    final uid = _auth.currentUser!.uid;

    // Listen to missions collection
    return _db
        .collection("missions")
        .where("active", isEqualTo: true)
        .snapshots()
        .asyncMap((missionSnapshot) async {
      List<Mission> missions = [];

      for (var doc in missionSnapshot.docs) {
        final missionData = doc.data();

        // Get user progress
        final userMissionDoc = await _db
            .collection("users")
            .doc(uid)
            .collection("missions")
            .doc(doc.id)
            .get();

        int progress = 0;
        bool completed = false;

        if (userMissionDoc.exists) {
          final data = userMissionDoc.data()!;
          progress = data["progress"] ?? 0;
          completed = data["completed"] ?? false;
        } else {
          // Create user mission entry if missing
          await _db
              .collection("users")
              .doc(uid)
              .collection("missions")
              .doc(doc.id)
              .set({
            "progress": 0,
            "completed": false,
          });
        }

        final mission = Mission(
          id: doc.id,
          type: missionData["type"],
          target: missionData["target"],
          rewardXP: missionData["rewardXP"],
          expiresAt:
          (missionData["expiresAt"] as Timestamp).toDate(),
          progress: progress,
          completed: completed,
        );

        // Auto-complete mission
        if (!completed && progress >= mission.target) {
          await completeMission(uid, mission);
        }

        missions.add(mission);
      }

      return missions;
    });
  }

  Future<void> updateMissionProgress(
      String type, int increment) async {
    final uid = _auth.currentUser!.uid;

    final missionsSnapshot = await _db
        .collection("missions")
        .where("active", isEqualTo: true)
        .where("type", isEqualTo: type)
        .get();

    for (var missionDoc in missionsSnapshot.docs) {
      final userMissionRef = _db
          .collection("users")
          .doc(uid)
          .collection("missions")
          .doc(missionDoc.id);

      await userMissionRef.update({
        "progress": FieldValue.increment(increment),
      });
    }
  }

  Future<void> completeMission(String uid, Mission mission) async {
    // Mark completed
    await _db
        .collection("users")
        .doc(uid)
        .collection("missions")
        .doc(mission.id)
        .update({
      "completed": true,
    });

    // Give XP
    await _db.collection("users").doc(uid).update({
      "xp": FieldValue.increment(mission.rewardXP),
    });

    print("Mission ${mission.id} completed!");
  }
}
