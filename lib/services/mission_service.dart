import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

class MissionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Random _random = Random();

  final List<Map<String, dynamic>> missionTemplates = [
    {"type": "walk_distance", "min": 200, "max": 800, "xp": 20},
    {"type": "capture_zones", "min": 1, "max": 3, "xp": 30},
    {"type": "visit_zone", "min": 1, "max": 1, "xp": 25},
    {"type": "stay_time", "min": 5, "max": 15, "xp": 20},
  ];

  Future<void> generateMissionsIfNeeded() async {
    final snapshot = await _db
        .collection("missions")
        .where("active", isEqualTo: true)
        .get();

    int activeCount = snapshot.docs.length;

    if (activeCount >= 3) return;

    int missionsToCreate = 3 - activeCount;

    for (int i = 0; i < missionsToCreate; i++) {
      await _createRandomMission();
    }
  }

  Future<void> _createRandomMission() async {
    final template = missionTemplates[_random.nextInt(missionTemplates.length)];

    final int target =
        template["min"] + _random.nextInt(template["max"] - template["min"] + 1);

    final now = DateTime.now();

    await _db.collection("missions").add({
      "type": template["type"],
      "target": target,
      "rewardXP": template["xp"],
      "createdAt": FieldValue.serverTimestamp(),
      "expiresAt": Timestamp.fromDate(now.add(const Duration(days: 1))),
      "active": true,
    });
  }

  Future<void> expireOldMissionsAndGenerateNew() async {
    final now = Timestamp.now();

    final expiredSnapshot = await _db
        .collection("missions")
        .where("active", isEqualTo: true)
        .where("expiresAt", isLessThan: now)
        .get();

    for (var doc in expiredSnapshot.docs) {
      await _db.collection("missions").doc(doc.id).update({
        "active": false,
      });

      // Optional: delete user progress for this mission
      await _deleteUserMissionProgress(doc.id);
    }

    // Generate new missions if needed
    await generateMissionsIfNeeded();
  }

  Future<void> _deleteUserMissionProgress(String missionId) async {
    final usersSnapshot = await _db.collection("users").get();

    for (var userDoc in usersSnapshot.docs) {
      await _db
          .collection("users")
          .doc(userDoc.id)
          .collection("missions")
          .doc(missionId)
          .delete();
    }
  }

}
