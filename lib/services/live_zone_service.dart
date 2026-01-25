import 'package:firebase_database/firebase_database.dart';
import '../services/user_service.dart';

class LiveZoneService {
  final DatabaseReference _db =
  FirebaseDatabase.instance.ref("liveZones");

  final UserService _userService = UserService();

  /// Capture a zone with ownership transfer
  Future<void> captureZoneWithSync({
    required String zoneId,
    required String newOwner,
  }) async {
    final zoneRef = _db.child(zoneId);

    // 🔍 Read current owner
    final snapshot = await zoneRef.get();

    String? oldOwner;
    int? lastTimestamp;

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      oldOwner = data["owner"];
      lastTimestamp = data["timestamp"];
    }

    // ❌ Prevent self-capture
    if (oldOwner == newOwner) return;

    // ⏱ Optional cooldown (60s)
    if (lastTimestamp != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastTimestamp < 60000) {
        print("Cooldown active for zone $zoneId");
        return;
      }
    }

    // ✅ Update live zone owner
    await zoneRef.set({
      "owner": newOwner,
      "timestamp": DateTime.now().millisecondsSinceEpoch,
    });

    // 🔁 Sync Firestore users
    await _userService.transferZoneOwnership(
      zoneId: zoneId,
      newOwner: newOwner,
      oldOwner: oldOwner,
    );

    print("Zone $zoneId ownership transferred");
  }

  /// Listen to all zones
  Stream<DatabaseEvent> listenToAllZones() {
    return _db.onValue;
  }
}
