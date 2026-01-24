import '../models/mission.dart';

class MissionController {
  // ================= PLAYER STATE =================
  static int totalXP = 0;
  static int totalSteps = 0;

  // ================= MISSIONS =================
  static List<Mission> missions = [
    Mission(
      id: 1,
      title: "Walk 500 Steps",
      description: "Reach 500 total steps",
      requiredSteps: 500,
      xp: 100,
    ),
    Mission(
      id: 2,
      title: "Walk 2000 Steps",
      description: "Reach 2000 total steps",
      requiredSteps: 2000,
      xp: 300,
    ),
    Mission(
      id: 3,
      title: "Walk 5000 Steps",
      description: "Reach 5000 total steps",
      requiredSteps: 5000,
      xp: 600,
    ),
  ];

  // ================= STEP UPDATE =================
  static void updateSteps(int steps) {
    totalSteps = steps;

    for (final mission in missions) {
      if (!mission.isCompleted) {
        mission.currentSteps = steps;

        if (mission.currentSteps >= mission.requiredSteps) {
          mission.isCompleted = true;
          totalXP += mission.xp;
        }
      }
    }
  }

  // ================= HELPERS =================
  static List<Mission> get activeMissions =>
      missions.where((m) => !m.isCompleted).toList();

  static List<Mission> get completedMissions =>
      missions.where((m) => m.isCompleted).toList();
}
