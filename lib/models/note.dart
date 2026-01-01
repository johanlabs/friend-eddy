class JournalNote {
  final String id;
  final String text;
  final DateTime createdAt;
  final String emoji;

  JournalNote({
    required this.id,
    required this.text,
    required this.createdAt,
    this.emoji = '📝',
  });
}