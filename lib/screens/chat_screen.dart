import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../core/theme/koteyo_tokens.dart';
import '../core/utils/format.dart';
import '../models/message.dart';
import '../ui/ui.dart';
import '../widgets/network_required.dart';

/// Messages privés et groupes.
///
/// Préparé pour un futur réseau : les conversations sont lues depuis SQLite,
/// mais cette version n'envoie ni ne reçoit aucun message.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);

    final conversations = _tab == 0
        ? app.conversations
        : app.conversations.where((c) => c.isGroup).toList();

    return SafeArea(
      child: Column(
        children: [
          ScreenHeader(
            title: 'Messages',
            actions: [
              IconButton(
                onPressed: () => showNetworkRequiredDialog(
                  context,
                  message: 'Écrire à quelqu’un nécessite un service en ligne.',
                ),
                tooltip: 'Nouveau message',
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: PillTabs(
                labels: const ['Récentes', 'Groupes'],
                selectedIndex: _tab,
                onChanged: (value) => setState(() => _tab = value),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: InfoBanner(
              message:
                  'Les messages privés et les groupes nécessitent un service '
                  'en ligne. Cette version de KOTEYO n’envoie ni ne reçoit aucun message.',
            ),
          ),
          Expanded(
            child: conversations.isEmpty
                ? EmptyState(
                    icon: Icons.chat_bubble_outline,
                    title: _tab == 0 ? 'Aucune conversation' : 'Aucun groupe',
                    message:
                        'Vos conversations apparaîtront ici quand le réseau '
                        'sera disponible.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: conversations.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) =>
                        _ConversationTile(conversation: conversations[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});

  final Conversation conversation;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: KoteyoAvatar(name: conversation.title, size: 46),
      title: Text(
        conversation.title,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        conversation.lastMessage ?? 'Aucun message',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(color: KoteyoColors.textSecondary),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatRelativeTime(conversation.updatedAt),
            style: const TextStyle(
              color: KoteyoColors.textSecondary,
              fontSize: 12,
            ),
          ),
          if (conversation.unreadCount > 0) ...[
            const SizedBox(height: 4),
            NavBadge(count: conversation.unreadCount),
          ],
        ],
      ),
      onTap: () => showNetworkRequiredDialog(
        context,
        message: 'Lire et envoyer des messages nécessite un service en ligne.',
      ),
    );
  }
}
