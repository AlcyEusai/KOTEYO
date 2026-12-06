import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/models/post.dart';
import 'package:koteyo/screens/search_screen.dart';

Post _post(String id, String text, {String author = 'Alex', String? image}) {
  return Post(
    id: id,
    authorId: 'u',
    authorName: author,
    text: text,
    createdAt: DateTime(2026, 11, 30),
    mediaType: image == null ? 'text' : 'image',
    mediaPath: image,
  );
}

void main() {
  final posts = [
    _post('1', 'Plage #voyage #sunset', image: '/m/1.jpg'),
    _post('2', 'Randonnée #voyage #nature'),
    _post('3', 'Recette de crêpes', author: 'Léa'),
  ];

  test('computeTrending : tri par fréquence puis alphabétique', () {
    final trending = computeTrending(posts);

    expect(trending.map((t) => t.tag), ['voyage', 'nature', 'sunset']);
    expect(trending.first.count, 2);
    expect(trending.first.imagePath, '/m/1.jpg');
    expect(trending.last.count, 1);
  });

  test('computeTrending : aucune publication, aucune tendance', () {
    expect(computeTrending(const []), isEmpty);
    expect(computeTrending([_post('x', 'sans hashtag')]), isEmpty);
  });

  test('searchPosts : texte, auteur et hashtag', () {
    expect(searchPosts(posts, ' CRÊPES ').map((p) => p.id), ['3']);
    expect(searchPosts(posts, 'léa').map((p) => p.id), ['3']);
    expect(searchPosts(posts, '#voyage').map((p) => p.id), ['1', '2']);
    expect(searchPosts(posts, '#absent'), isEmpty);
    expect(searchPosts(posts, '   '), posts);
  });
}
