class CommentModel {
  final String username;
  final String message;
  final DateTime timestamp;

  CommentModel({
    required this.username,
    required this.message,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}
