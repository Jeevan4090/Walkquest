import 'package:cloud_firestore/cloud_firestore.dart';

class Mission {
  final String id;
  final String type;
  final int target;
  final int rewardXP;
  final DateTime expiresAt;
  int progress;
  bool completed;

  Mission({
    required this.id,
    required this.type,
    required this.target,
    required this.rewardXP,
    required this.expiresAt,
    required this.progress,
    required this.completed,
  });

  factory Mission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Mission(
      id: doc.id,
      type: data['type'],
      target: data['target'],
      rewardXP: data['rewardXP'],
      expiresAt: (data['expiresAt'] as Timestamp).toDate(),
      progress: data['progress'],
      completed: data['completed'],
    );
  }
}
