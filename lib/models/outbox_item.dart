/// Élément de la file d'attente de synchronisation différée.
class OutboxItem {
  const OutboxItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.createdAt,
    this.attempts = 0,
    this.lastError,
  });

  final String id;

  /// `post`, `comment`, `like`…
  final String entityType;
  final String entityId;

  /// `create` ou `delete`.
  final String operation;
  final DateTime createdAt;
  final int attempts;
  final String? lastError;

  factory OutboxItem.fromMap(Map<String, Object?> map) => OutboxItem(
        id: map['id'] as String,
        entityType: map['entity_type'] as String,
        entityId: map['entity_id'] as String,
        operation: map['operation'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        attempts: (map['attempts'] as int?) ?? 0,
        lastError: map['last_error'] as String?,
      );
}
