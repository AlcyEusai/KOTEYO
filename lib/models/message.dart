/// Conversation privée ou groupe. Préparé pour le futur réseau : aucune
/// conversation n'est créée par cette version de l'application.
class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.isGroup,
    required this.createdAt,
    required this.updatedAt,
    this.lastMessage,
    this.unreadCount = 0,
  });

  final String id;
  final String title;
  final bool isGroup;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? lastMessage;
  final int unreadCount;

  factory Conversation.fromMap(Map<String, Object?> map) => Conversation(
        id: map['id'] as String,
        title: map['title'] as String,
        isGroup: ((map['is_group'] as int?) ?? 0) == 1,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
        lastMessage: map['last_message'] as String?,
        unreadCount: (map['unread_count'] as int?) ?? 0,
      );
}

class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    this.syncStatus = 'pending',
    this.isRead = true,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final String syncStatus;
  final bool isRead;

  factory Message.fromMap(Map<String, Object?> map) => Message(
        id: map['id'] as String,
        conversationId: map['conversation_id'] as String,
        senderId: map['sender_id'] as String,
        text: map['text'] as String,
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        syncStatus: map['sync_status'] as String? ?? 'pending',
        isRead: ((map['is_read'] as int?) ?? 1) == 1,
      );
}
