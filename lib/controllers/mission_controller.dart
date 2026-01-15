import '../models/mission.dart';

class MissionController {
  static int totalXP = 0;

  static int steps = 0;
  static int visitedAreas = 0;
  static int capturedAreas = 0;

  static Set<int> visitedSet = {};

  static List<Mission> missions = [
    Mission(
      id: 1,
      title: "Walk 500 Steps",
      description: "Walk around campus and reach 500 steps.",
      xp: 100,
    ),
    Mission(
      id: 2,
      title: "Capture Area 3",
      description: "Enter Library / CSE area to capture it.",
      xp: 150,
    ),
    Mission(
      id: 3,
      title: "Visit 3 Different Areas",
      description: "Go to 3 unique campus locations.",
      xp: 200,
    ),
    Mission(
      id: 4,
      title: "Capture 5 Territories",
      description: "Capture 5 or more map areas.",
      xp: 300,
    ),
  ];

  static void completeMissionById(int id) {
    Mission mission = missions.firstWhere((m) => m.id == id);
    if (!mission.isCompleted) {
      mission.isCompleted = true;
      totalXP += mission.xp;
    }
  }
}
