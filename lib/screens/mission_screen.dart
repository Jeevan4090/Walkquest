import 'package:flutter/material.dart';
import 'package:walkquest1/models/mission.dart';
import '../controllers/mission_controller.dart';

class MissionScreen extends StatelessWidget {
  // ✅ ADD THIS
  final List<Mission> missions;

  // ✅ ADD THIS CONSTRUCTOR
  const MissionScreen({
    super.key,
    required this.missions,
  });

  // ---------------- TITLE ----------------
  String missionTitle(Mission m) {
    switch (m.type) {
      case "walk_distance":
        return "Walk ${m.target} meters";
      case "capture_zones":
        return "Capture ${m.target} zones";
      case "visit_zone":
        return "Visit a new zone";
      case "stay_time":
        return "Stay active for ${m.target} minutes";
      default:
        return "Mission";
    }
  }

  // ---------------- DESCRIPTION ----------------
  String missionDescription(Mission m) {
    final h = m.expiresAt.hour.toString().padLeft(2, '0');
    final min = m.expiresAt.minute.toString().padLeft(2, '0');
    return "Complete before $h:$min";
  }

  // ---------------- PROGRESS ----------------
  Widget missionProgress(Mission m) {
    double progress = m.progress / m.target;
    if (progress > 1) progress = 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: 8,
          color: progress == 1 ? Colors.green : Colors.orange,
          backgroundColor: Colors.grey.shade300,
        ),
        const SizedBox(height: 6),
        Text(
          "${(progress * 100).toInt()}%",
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  // ---------------- MISSION CARD ----------------
  Widget missionCard(Mission m) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              missionTitle(m),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              missionDescription(m),
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey[700],
              ),
            ),

            const SizedBox(height: 16),

            // Progress
            missionProgress(m),

            const SizedBox(height: 16),

            // XP + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "XP: ${m.rewardXP}",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                m.completed
                    ? const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 32,
                      )
                    : const Text(
                        "In Progress",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- BUILD ----------------
  @override
  Widget build(BuildContext context) {
    if (missions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Missions"),
          centerTitle: true,
        ),
        body: const Center(
          child: Text(
            "No active missions",
            style: TextStyle(fontSize: 16),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Missions"),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: missions.length,
        itemBuilder: (context, index) {
          return missionCard(missions[index]);
        },
      ),
    );
  }
}
