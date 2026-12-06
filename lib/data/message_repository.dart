import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../models/message.dart';
import 'app_database.dart';

/// Conversations et messages stockés localement. Préparé pour un futur
/// réseau : cette version n'échange aucun message avec d'autres personnes.
class MessageRepository {
  MessageRepository(this.database);

  final AppDatabase database;
  static const _uuid = Uuid();

  static const _conversationsQuery = '''
    SELECT c.*,
      (SELECT m.text FROM messages m
        WHERE m.conversation_id = c.id
        ORDER BY m.created_at DESC LIMIT 1) AS last_message,
      (SELECT COUNT(*) FROM messages m
        WHERE m.conversation_id = c.id AND m.is_read = 0) AS unread_count
    FROM conversations c
    ORDER BY c.updated_at DESC
  ''';

  Future<List<Conversation>> conversations() async {
    final rows = await database.db.rawQuery(_conversationsQuery);
    return rows.map(Conversation.fromMap).toList();
  }

  Future<int> unreadTotal() async {
    final result = await database.db.rawQuery(
      'SELECT COUNT(*) FROM messages WHERE is_read = 0',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<Conversation> createConversation({
    required String title,
    bool isGroup = false,
  }) async {
    final name = title.trim();
    if (name.isEmpty) {
      throw ArgumentError('Le titre de la conversation est obligatoire.');
    }

    final now = DateTime.now();
    final id = _uuid.v4();

    await database.db.insert('conversations', {
      'id': id,
      'title': name,
      'is_group': isGroup ? 1 : 0,
      'created_at': now.millisecondsSinceEpoch,
      'updated_at': now.millisecondsSinceEpoch,
    });

    return Conversation(
      id: id,
      title: name,
      isGroup: isGroup,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<List<Message>> messages(String conversationId) async {
    final rows = await database.db.query(
      'messages',
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
      orderBy: 'created_at ASC',
    );
    return rows.map(Message.fromMap).toList();
  }

  /// Ajoute un message à la conversation. Il reste `pending` : rien n'est
  /// envoyé tant qu'aucun transport réseau n'existe.
  Future<Message> addMessage({
    required String conversationId,
    required String senderId,
    required String text,
    bool isRead = true,
  }) async {
    final content = text.trim();
    if (content.isEmpty) {
      throw ArgumentError('Le message ne peut pas être vide.');
    }

    final now = DateTime.now();
    final id = _uuid.v4();

    await database.db.transaction((txn) async {
      await txn.insert('messages', {
        'id': id,
        'conversation_id': conversationId,
        'sender_id': senderId,
        'text': content,
        'created_at': now.millisecondsSinceEpoch,
        'sync_status': 'pending',
        'is_read': isRead ? 1 : 0,
      });
      await txn.update(
        'conversations',
        {'updated_at': now.millisecondsSinceEpoch},
        where: 'id = ?',
        whereArgs: [conversationId],
      );
    });

    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: content,
      createdAt: now,
      isRead: isRead,
    );
  }

  Future<void> markConversationRead(String conversationId) async {
    await database.db.update(
      'messages',
      {'is_read': 1},
      where: 'conversation_id = ?',
      whereArgs: [conversationId],
    );
  }
}
