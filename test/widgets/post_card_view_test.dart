import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/core/theme/koteyo_theme.dart';
import 'package:koteyo/models/post.dart';
import 'package:koteyo/widgets/post_card.dart';

Widget host(Widget child) => MaterialApp(
      theme: buildKoteyoTheme(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

final _created = DateTime(2026, 11, 30, 10);
final _now = DateTime(2026, 11, 30, 12);

Post _post({
  bool liked = false,
  bool favorite = false,
  String syncStatus = 'pending',
}) {
  return Post(
    id: 'p1',
    authorId: 'u1',
    authorName: 'Alex',
    text: 'Belle journée #nature',
    createdAt: _created,
    likeCount: 1500,
    commentCount: 7,
    likedByMe: liked,
    favoritedByMe: favorite,
    syncStatus: syncStatus,
  );
}

void main() {
  testWidgets('affiche auteur, date relative, texte et compteurs', (tester) async {
    await tester.pumpWidget(
      host(
        PostCardView(
          post: _post(),
          now: _now,
          onLike: () {},
          onFavorite: () {},
          onComment: () {},
          onCopy: () {},
        ),
      ),
    );

    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Il y a 2 h'), findsOneWidget);
    expect(find.text('1.5K'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('En attente'), findsOneWidget);
  });

  testWidgets('les actions déclenchent les callbacks', (tester) async {
    var likes = 0;
    var comments = 0;
    var favorites = 0;
    var copies = 0;

    await tester.pumpWidget(
      host(
        PostCardView(
          post: _post(),
          now: _now,
          onLike: () => likes++,
          onFavorite: () => favorites++,
          onComment: () => comments++,
          onCopy: () => copies++,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.tap(find.byIcon(Icons.chat_bubble_outline));
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.tap(find.byIcon(Icons.content_copy_outlined));

    expect(likes, 1);
    expect(comments, 1);
    expect(favorites, 1);
    expect(copies, 1);
  });

  testWidgets('états aimé et favori', (tester) async {
    await tester.pumpWidget(
      host(
        PostCardView(
          post: _post(liked: true, favorite: true),
          now: _now,
          onLike: () {},
          onFavorite: () {},
          onComment: () {},
          onCopy: () {},
        ),
      ),
    );

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.bookmark), findsOneWidget);
  });

  testWidgets('le badge reflète l’état de synchronisation', (tester) async {
    Future<void> pump(String status) {
      return tester.pumpWidget(
        host(
          PostCardView(
            post: _post(syncStatus: status),
            now: _now,
            onLike: () {},
            onFavorite: () {},
            onComment: () {},
            onCopy: () {},
          ),
        ),
      );
    }

    await pump('local_only');
    expect(find.text('Local'), findsOneWidget);

    await pump('synced');
    expect(find.text('Synchronisé'), findsOneWidget);
  });

  testWidgets('menu : pas de « Supprimer » sans onDelete', (tester) async {
    await tester.pumpWidget(
      host(
        PostCardView(
          post: _post(),
          now: _now,
          onLike: () {},
          onFavorite: () {},
          onComment: () {},
          onCopy: () {},
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();

    expect(find.text('Copier le texte'), findsOneWidget);
    expect(find.text('Supprimer'), findsNothing);
  });

  testWidgets('menu : « Supprimer » appelle onDelete', (tester) async {
    var deleted = false;

    await tester.pumpWidget(
      host(
        PostCardView(
          post: _post(),
          now: _now,
          onLike: () {},
          onFavorite: () {},
          onComment: () {},
          onCopy: () {},
          onDelete: () => deleted = true,
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.more_horiz));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
  });
}
