import 'package:flutter/material.dart';

import '../core/l10n.dart';
import '../widgets/common.dart';

/// There is no chat design yet. This keeps the Chat buttons working
/// until the chat screen is designed and built.
class ChatPlaceholderScreen extends StatelessWidget {
  const ChatPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final who = ModalRoute.of(context)?.settings.arguments;
    final name = who is String ? who : null;

    return TasklyScaffold(
      body: Column(
        children: [
          AppHeader(
            title: name == null
                ? context.tr('Chat', 'چیٹ')
                : context.tr('Chat with $name', '$name سے چیٹ'),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: EmptyStateCard(
              icon: Icons.chat_bubble_outline_rounded,
              title: context.tr('Chat is coming soon', 'چیٹ جلد آ رہی ہے'),
              message: context.tr(
                'Messages with your customer or worker will appear here.',
                'آپ کے کسٹمر یا کاریگر کے پیغامات یہاں نظر آئیں گے۔',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
