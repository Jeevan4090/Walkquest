
import 'package:cloud_firestore/cloud_firestore.dart';
class Mission {
  final int id;
  final String title;
  final String description;
  final int requiredSteps;
  final int xp;

  int currentSteps;
  bool isCompleted;


  Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.requiredSteps,
    required this.xp,
    this.currentSteps = 0,
    this.isCompleted = false,
  });

  double get progress =>
      (currentSteps / requiredSteps).clamp(0.0, 1.0);



  
  factory Mission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Mission(
      id: doc.id,
      type: data['type'],
      target: data['target'],
      xp: data['rewardXP'],
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      progress: data['progress'],
      completed: data['completed'],
    );
  }
}
