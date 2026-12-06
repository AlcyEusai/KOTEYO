class Profile {
  const Profile({
    required this.id,
    required this.displayName,
    required this.handle,
    required this.createdAt,
    this.bio = '',
    this.avatarPath,
  });

  final String id;
  final String displayName;

  /// Pseudo, avec ou sans « @ » selon l'origine des données.
  final String handle;
  final DateTime createdAt;
  final String bio;
  final String? avatarPath;

  /// Pseudo prêt à afficher : toujours un seul « @ » devant.
  String get displayHandle {
    var value = handle.trim();
    while (value.startsWith('@')) {
      value = value.substring(1);
    }
    return '@$value';
  }

  Profile copyWith({
    String? displayName,
    String? handle,
    String? bio,
    String? avatarPath,
    bool clearAvatar = false,
  }) {
    return Profile(
      id: id,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      createdAt: createdAt,
      bio: bio ?? this.bio,
      avatarPath: clearAvatar ? null : (avatarPath ?? this.avatarPath),
    );
  }

  factory Profile.fromMap(Map<String, Object?> map) => Profile(
        id: map['id'] as String,
        displayName: map['display_name'] as String,
        handle: map['handle'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        bio: map['bio'] as String? ?? '',
        avatarPath: map['avatar_path'] as String?,
      );
}
