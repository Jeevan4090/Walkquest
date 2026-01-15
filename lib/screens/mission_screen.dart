import 'package:flutter/material.dart';
import '../models/mission.dart';
import '../controllers/mission_controller.dart';

class MissionScreen extends StatefulWidget {
  @override
  _MissionScreenState createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {

  List<Mission> missions = MissionController.missions;

  // Show mission complete popup
  void showCompletedPopup(String title, int xp) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Mission Completed!"),
        content: Text("$title\nXP Earned: $xp"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("OK"),
          )
        ],
      ),
    );
  }

  // Update progress UI
  Widget missionProgress(Mission m) {
    double progress = 0;

    // Assign progress based on mission type
    if (m.id == 1) {
      progress = MissionController.steps / 500;
    } else if (m.id == 2) {
      progress = m.isCompleted ? 1 : 0;
    } else if (m.id == 3) {
      progress = MissionController.visitedAreas / 3;
    } else if (m.id == 4) {
      progress = MissionController.capturedAreas / 5;
    }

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
        SizedBox(height: 6),
        Text("${(progress * 100).toInt()}%", style: TextStyle(fontSize: 12)),
      ],
    );
  }

  // Mission card UI
  Widget missionCard(Mission m) {
    return Card(
      elevation: 5,
      margin: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Title
            Text(
              m.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),

            // Description
            Text(
              m.description,
              style: TextStyle(fontSize: 15, color: Colors.grey[700]),
            ),
            SizedBox(height: 16),

            // Progress Bar
            missionProgress(m),
            SizedBox(height: 16),

            // XP + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("XP: ${m.xp}",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                m.isCompleted
                    ? Icon(Icons.check_circle, color: Colors.green, size: 32)
                    : ElevatedButton(
                        onPressed: () {
                          setState(() {
                            m.isCompleted = true;
                          });
                          showCompletedPopup(m.title, m.xp);
                        },
                        child: Text("Mark Complete"),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text("Missions"),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(
              child: Text(
                "XP: ${MissionController.totalXP}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {});
        },
        child: ListView.builder(
          itemCount: missions.length,
          itemBuilder: (context, index) {
            return missionCard(missions[index]);
          },
        ),
      ),
    );
  }
}

