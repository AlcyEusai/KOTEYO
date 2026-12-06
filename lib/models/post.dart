class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.createdAt,
    this.mediaType = 'text',
    this.mediaPath,
    this.visibility = 'everyone',
    this.syncStatus = 'pending',
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByMe = false,
    this.favoritedByMe = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime createdAt;

  /// `text`, `image` ou `video`.
  final String mediaType;
  final String? mediaPath;

  /// `everyone` ou `local_only` (jamais envoyé, même si un réseau arrive).
  final String visibility;

  /// `pending`, `synced` ou `local_only`.
  final String syncStatus;

  final int likeCount;
  final int commentCount;
  final bool likedByMe;
  final bool favoritedByMe;

  bool get hasMedia => mediaPath != null && mediaPath!.isNotEmpty;
  bool get isVideo => mediaType == 'video' && hasMedia;
  bool get isImage => mediaType == 'image' && hasMedia;
  bool get isLocalOnly => visibility == 'local_only';

  Post copyWith({
    int? likeCount,
    int? commentCount,
    bool? likedByMe,
    bool? favoritedByMe,
  }) {
    return Post(
      id: id,
      authorId: authorId,
      authorName: authorName,
      text: text,
      createdAt: createdAt,
      mediaType: mediaType,
      mediaPath: mediaPath,
      visibility: visibility,
      syncStatus: syncStatus,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByMe: likedByMe ?? this.likedByMe,
      favoritedByMe: favoritedByMe ?? this.favoritedByMe,
    );
  }

  factory Post.fromMap(Map<String, Object?> map) => Post(
    id: map['id'] as String,
    authorId: map['author_id'] as String,
    authorName: map['author_name'] as String,
    text: map['text'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    mediaType: map['media_type'] as String? ?? 'text',
    mediaPath: map['media_path'] as String?,
    visibility: map['visibility'] as String? ?? 'everyone',
    syncStatus: map['sync_status'] as String? ?? 'pending',
    likeCount: (map['like_count'] as int?) ?? 0,
    commentCount: (map['comment_count'] as int?) ?? 0,
    likedByMe: ((map['liked_by_me'] as int?) ?? 0) == 1,
    favoritedByMe: ((map['favorited_by_me'] as int?) ?? 0) == 1,
  );
}
