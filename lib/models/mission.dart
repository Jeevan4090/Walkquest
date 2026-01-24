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
}
