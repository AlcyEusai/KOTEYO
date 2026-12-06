/// Communauté. Préparée pour le futur réseau : aucune communauté n'est créée
/// ni découverte par cette version de l'application.
class Community {
  const Community({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
    this.memberCount = 0,
    this.isJoined = false,
  });

  final String id;
  final String name;
  final String description;
  final DateTime createdAt;
  final int memberCount;
  final bool isJoined;

  factory Community.fromMap(Map<String, Object?> map) => Community(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        memberCount: (map['member_count'] as int?) ?? 0,
        isJoined: ((map['is_joined'] as int?) ?? 0) == 1,
      );
}
