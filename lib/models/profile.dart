class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    required this.handle,
    required this.createdAt,
  });

  final String id;
  final String displayName;
  final String handle;
  final DateTime createdAt;

  factory Profile.fromMap(Map<String, Object?> map) => Profile(
        id: map['id'] as String,
        displayName: map['display_name'] as String,
        handle: map['handle'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      );
}
