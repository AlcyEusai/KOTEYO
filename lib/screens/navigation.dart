import 'package:flutter/material.dart';

import '../ui/ui.dart';
import 'post_detail_screen.dart';
import 'publish_screen.dart';

/// Pousse une page plein écran avec le fond KOTEYO et la zone sûre.
Future<T?> pushKoteyoPage<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    MaterialPageRoute<T>(builder: (_) => KoteyoPage(child: page)),
  );
}

Future<void> openPublishScreen(BuildContext context) {
  return Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => const PublishScreen(),
    ),
  );
}

Future<void> openPostDetail(BuildContext context, String postId) {
  return pushKoteyoPage<void>(context, PostDetailScreen(postId: postId));
}
