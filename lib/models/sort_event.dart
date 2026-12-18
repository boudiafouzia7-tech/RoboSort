class SortEvent {
  final int id;
  final String category;
  final DateTime timestamp;

  const SortEvent({
    required this.id,
    required this.category,
    required this.timestamp,
  });
}