import 'package:flutter_test/flutter_test.dart';
import 'package:koteyo/models/post.dart';
import 'package:koteyo/models/profile.dart';

void main() {
  test('Post.fromMap converts database data correctly', () {
    final post = Post.fromMap({
      'id': 'post-001',
      'author_id': 'user-001',
      'author_name': 'Eusai',
      'text': 'Bienvenue sur KOTEYO',
      'created_at': 1795950000000,
    });

    expect(post.id, 'post-001');
    expect(post.authorName, 'Eusai');
    expect(post.text, 'Bienvenue sur KOTEYO');
  });

  test('Profile.fromMap converts database data correctly', () {
    final profile = Profile.fromMap({
      'id': 'user-001',
      'display_name': 'Eusai',
      'handle': '@eusai',
      'created_at': 1795950000000,
    });

    expect(profile.id, 'user-001');
    expect(profile.displayName, 'Eusai');
    expect(profile.handle, '@eusai');
  });
}
