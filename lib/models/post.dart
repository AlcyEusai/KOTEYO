class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.mediaType = 'text',
    this.mediaPath,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime createdAt;
  final String mediaType;
  final String? mediaPath;

  bool get hasMedia => mediaPath != null && mediaPath!.isNotEmpty;

  factory Post.fromMap(Map<String, Object?> map) => Post(
    id: map['id'] as String,
    authorId: map['author_id'] as String,
    authorName: map['author_name'] as String,
    text: map['text'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    mediaType: map['media_type'] as String? ?? 'text',
    mediaPath: map['media_path'] as String?,
  );
}
