import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/app_scope.dart';
import '../app/route_observer.dart';
import '../core/theme/koteyo_tokens.dart';
import '../ui/ui.dart';
import '../widgets/feed_post_page.dart';
import 'navigation.dart';

/// Fil vidéo vertical plein écran (mobile) : « Pour toi » / « Abonnements ».
class VideoFeedScreen extends StatefulWidget {
  const VideoFeedScreen({super.key, required this.onSearch});

  final VoidCallback onSearch;

  @override
  State<VideoFeedScreen> createState() => _VideoFeedScreenState();
}

class _VideoFeedScreenState extends State<VideoFeedScreen> with RouteAware {
  final PageController _pageController = PageController();

  int _tab = 0;
  int _page = 0;
  bool _covered = false;
  ModalRoute<void>? _route;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route != null && route != _route) {
      if (_route != null) koteyoRouteObserver.unsubscribe(this);
      _route = route;
      koteyoRouteObserver.subscribe(this, route);
    }
  }

  // Une autre page recouvre le fil : on met les vidéos en pause.
  @override
  void didPushNext() => setState(() => _covered = true);

  @override
  void didPopNext() => setState(() => _covered = false);

  @override
  void dispose() {
    koteyoRouteObserver.unsubscribe(this);
    _pageController.dispose();
    super.dispose();
  }

  void _changeTab(int index) {
    if (index == _tab) return;
    setState(() {
      _tab = index;
      _page = 0;
    });
    if (_pageController.hasClients) {
      _pageController.jumpToPage(0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final posts = _tab == 0 ? app.posts : app.followingPosts;
    final currentPage = math.min(_page, math.max(0, posts.length - 1));

    final Widget content;

    if (posts.isEmpty) {
      content = _tab == 0
          ? EmptyState(
              icon: Icons.video_library_outlined,
              title: 'Aucune publication',
              message:
                  'Créez votre première vidéo, photo ou texte : '
                  'elle apparaîtra ici, même sans Internet.',
              action: GradientButton(
                label: 'Créer une publication',
                expand: false,
                icon: Icons.add,
                onPressed: () => openPublishScreen(context),
              ),
            )
          : const EmptyState(
              icon: Icons.people_outline,
              title: 'Aucun abonnement',
              message:
                  'Les abonnements nécessitent un service en ligne qui '
                  'n’existe pas encore dans cette version.',
            );
    } else {
      content = PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.vertical,
        allowImplicitScrolling: true,
        itemCount: posts.length,
        onPageChanged: (index) => setState(() => _page = index),
        itemBuilder: (context, index) => FeedPostPage(
          key: ValueKey(posts[index].id),
          post: posts[index],
          active: index == currentPage && !_covered,
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: KoteyoColors.backgroundDeep),
        content,
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: KoteyoGradients.scrimTop),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    const SizedBox(width: 48),
                    Expanded(
                      child: Center(
                        child: UnderlineTabs(
                          labels: const ['Pour toi', 'Abonnements'],
                          selectedIndex: _tab,
                          onChanged: _changeTab,
                          fontSize: 16,
                          spacing: 22,
                          inactiveColor: Colors.white70,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: widget.onSearch,
                      tooltip: 'Rechercher',
                      icon: const Icon(Icons.search, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
