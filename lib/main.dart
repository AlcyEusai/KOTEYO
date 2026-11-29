import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'data/social_repository.dart';
import 'models/post.dart';
import 'models/profile.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  await database.initialize();
  final repository = SocialRepository(database);
  await repository.ensureLocalProfile();
  runApp(OfflineCoreApp(repository: repository));
}

class OfflineCoreApp extends StatelessWidget {
  const OfflineCoreApp({super.key, required this.repository});

  final SocialRepository repository;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF10B981);
    return MaterialApp(
      title: 'OFFLINECORE Social',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: HomePage(repository: repository),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.repository});
  final SocialRepository repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  List<Post> _posts = [];
  Profile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final results = await Future.wait([
      widget.repository.getPosts(),
      widget.repository.getLocalProfile(),
    ]);
    if (!mounted) return;
    setState(() {
      _posts = results[0] as List<Post>;
      _profile = results[1] as Profile?;
      _loading = false;
    });
  }

  Future<void> _createPost() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle publication'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 5,
          maxLength: 2000,
          decoration: const InputDecoration(
            hintText: 'Que veux-tu partager ?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Publier'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (text == null || text.isEmpty) return;
    await widget.repository.createTextPost(text);
    await _refresh();
    if (mounted) setState(() => _tab = 0);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _FeedPage(posts: _posts, loading: _loading, onRefresh: _refresh),
      _DiscoverPage(),
      _ProfilePage(profile: _profile, postCount: _posts.length),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'OFFLINECORE',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Chip(
              avatar: Icon(Icons.wifi_off, size: 16),
              label: Text('Hors ligne'),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[_tab]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createPost,
        icon: const Icon(Icons.add),
        label: const Text('Publier'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Découvrir'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _FeedPage extends StatelessWidget {
  const _FeedPage({required this.posts, required this.loading, required this.onRefresh});
  final List<Post> posts;
  final bool loading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (posts.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          children: const [
            SizedBox(height: 110),
            Icon(Icons.public, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Center(child: Text('Ton fil commence ici')),
            SizedBox(height: 8),
            Center(child: Text('Publie un premier message avec le bouton +.')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
        itemCount: posts.length,
        itemBuilder: (context, index) {
          final post = posts[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const CircleAvatar(child: Icon(Icons.person)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(post.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(_formatDate(post.createdAt), style: Theme.of(context).textTheme.bodySmall),
                      ]),
                    ),
                    const Icon(Icons.more_horiz),
                  ]),
                  const SizedBox(height: 14),
                  Text(post.text, style: Theme.of(context).textTheme.bodyLarge),
                  const SizedBox(height: 14),
                  const Divider(),
                  const Row(children: [
                    Icon(Icons.favorite_border, size: 19),
                    SizedBox(width: 6),
                    Text('J’aime'),
                    SizedBox(width: 24),
                    Icon(Icons.mode_comment_outlined, size: 19),
                    SizedBox(width: 6),
                    Text('Commenter'),
                    SizedBox(width: 24),
                    Icon(Icons.share_outlined, size: 19),
                    SizedBox(width: 6),
                    Text('Partager'),
                  ]),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}

class _DiscoverPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.explore, size: 56, color: Colors.grey),
        SizedBox(height: 12),
        Text('Découvrir', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('La découverte des contenus locaux et du réseau sera ajoutée dans une prochaine version.', textAlign: TextAlign.center),
      ]),
    ),
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.profile, required this.postCount});
  final Profile? profile;
  final int postCount;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const CircleAvatar(radius: 38, child: Icon(Icons.person, size: 38)),
      const SizedBox(height: 12),
      Text(profile?.displayName ?? 'Utilisateur local', style: Theme.of(context).textTheme.titleLarge),
      Text('@${profile?.handle ?? 'local'}'),
      const SizedBox(height: 12),
      Text('$postCount publication(s)'),
      const SizedBox(height: 8),
      const Chip(label: Text('Identité stockée sur cet appareil')),
    ]),
  );
}
