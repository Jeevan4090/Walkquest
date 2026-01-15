class Mission {
  final int id;
  final String title;
  final String description;
  final int xp;

  bool isCompleted;

  Mission({
    required this.id,
    required this.title,
    required this.description,
    required this.xp,
    this.isCompleted = false,
  });
}
