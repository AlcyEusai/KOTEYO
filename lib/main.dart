import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'data/social_repository.dart';
import 'models/post.dart';
import 'models/profile.dart';
import 'screens/publish_screen.dart';
import 'widgets/post_card.dart';

const koteyoGreen = Color(0xFF10B981);
const koteyoDark = Color(0xFF10251E);
const koteyoBackground = Color(0xFFF5F7F6);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final database = AppDatabase();
  await database.initialize();

  final repository = SocialRepository(database);
  await repository.ensureLocalProfile();

  runApp(KoteyoApp(repository: repository));
}

class KoteyoApp extends StatelessWidget {
  const KoteyoApp({super.key, required this.repository});

  final SocialRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KOTEYO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: koteyoGreen,
          primary: koteyoGreen,
        ),
        scaffoldBackgroundColor: koteyoBackground,
        fontFamily: 'Arial',
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE9EFEC)),
          ),
        ),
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
  String _searchQuery = '';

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

  Future<void> _openPublishScreen() async {
    final published = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PublishScreen(repository: widget.repository),
      ),
    );

    if (published == true) {
      await _refresh();
      if (mounted) setState(() => _tab = 0);
    }
  }

  List<Post> get _filteredPosts {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _posts;

    return _posts.where((post) {
      return post.text.toLowerCase().contains(query) ||
          post.authorName.toLowerCase().contains(query);
    }).toList();
  }

  Widget _currentPage() {
    switch (_tab) {
      case 1:
        return const DiscoverPage();
      case 2:
        return ProfilePage(
          profile: _profile,
          postCount: _posts.length,
        );
      default:
        return FeedPage(
          posts: _filteredPosts,
          loading: _loading,
          onRefresh: _refresh,
          onPublish: _openPublishScreen,
          searchQuery: _searchQuery,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1000;

        if (isDesktop) {
          return Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  DesktopHeader(
                    profile: _profile,
                    onSearch: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DesktopSidebar(
                          selectedIndex: _tab,
                          onSelect: (value) => setState(() => _tab = value),
                          profile: _profile,
                        ),
                        Expanded(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 850,
                              ),
                              child: _currentPage(),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 285,
                          child: DesktopRightPanel(
                            profile: _profile,
                            postCount: _posts.length,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: _openPublishScreen,
              backgroundColor: koteyoGreen,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit),
              label: const Text('Publier'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const KoteyoBrand(compact: true),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: _OfflineChip(),
              ),
            ],
          ),
          body: SafeArea(child: _currentPage()),
          floatingActionButton: _tab == 0
              ? FloatingActionButton(
                  onPressed: _openPublishScreen,
                  backgroundColor: koteyoGreen,
                  foregroundColor: Colors.white,
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (value) {
              setState(() => _tab = value);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Accueil',
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Découvrir',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil',
              ),
            ],
          ),
        );
      },
    );
  }
}

class KoteyoBrand extends StatelessWidget {
  const KoteyoBrand({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 48,
          height: compact ? 34 : 48,
          decoration: BoxDecoration(
            color: koteyoGreen,
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(
            Icons.eco,
            color: Colors.white,
            size: 27,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'KOTEYO',
          style: TextStyle(
            fontSize: compact ? 21 : 27,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
            color: koteyoDark,
          ),
        ),
      ],
    );
  }
}

class _OfflineChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F8EF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off, size: 15, color: Color(0xFF078653)),
          SizedBox(width: 6),
          Text(
            'Hors ligne',
            style: TextStyle(
              color: Color(0xFF078653),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class DesktopHeader extends StatelessWidget {
  const DesktopHeader({
    super.key,
    required this.profile,
    required this.onSearch,
  });

  final Profile? profile;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE9EFEC)),
        ),
      ),
      child: Row(
        children: [
          const SizedBox(width: 225, child: KoteyoBrand()),
          const SizedBox(width: 24),
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: TextField(
                onChanged: onSearch,
                decoration: InputDecoration(
                  hintText: 'Rechercher dans les publications...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: koteyoBackground,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
          _OfflineChip(),
          const SizedBox(width: 18),
          const CircleAvatar(
            backgroundColor: Color(0xFFE3F8EF),
            child: Icon(Icons.person, color: koteyoGreen),
          ),
        ],
      ),
    );
  }
}

class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
    required this.profile,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Profile? profile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 225,
      padding: const EdgeInsets.fromLTRB(14, 24, 14, 18),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Color(0xFFE9EFEC)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(12, 0, 12, 24),
            child: Text(
              'MENU PRINCIPAL',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.1,
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _SidebarItem(
            icon: Icons.home_outlined,
            label: 'Accueil',
            selected: selectedIndex == 0,
            onTap: () => onSelect(0),
          ),
          _SidebarItem(
            icon: Icons.explore_outlined,
            label: 'Découvrir',
            selected: selectedIndex == 1,
            onTap: () => onSelect(1),
          ),
          _SidebarItem(
            icon: Icons.person_outline,
            label: 'Profil',
            selected: selectedIndex == 2,
            onTap: () => onSelect(2),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: koteyoBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.wifi_off, color: koteyoGreen),
                SizedBox(height: 8),
                Text(
                  'Mode hors ligne',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  'Tes publications sont conservées sur cet appareil.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'KOTEYO • v0.3',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: ListTile(
        onTap: onTap,
        selected: selected,
        selectedTileColor: const Color(0xFFE3F8EF),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        leading: Icon(
          icon,
          color: selected ? koteyoGreen : koteyoDark,
        ),
        title: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? const Color(0xFF078653) : koteyoDark,
          ),
        ),
      ),
    );
  }
}

class DesktopRightPanel extends StatelessWidget {
  const DesktopRightPanel({
    super.key,
    required this.profile,
    required this.postCount,
  });

  final Profile? profile;
  final int postCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 18, 18, 18),
      child: ListView(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ton profil',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 18),
                  const Center(
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: Color(0xFFE3F8EF),
                      child: Icon(
                        Icons.person,
                        size: 36,
                        color: koteyoGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      profile?.displayName ?? 'Utilisateur local',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: Text(
                      '@${profile?.handle ?? 'local'}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 28),
                  Center(
                    child: Text(
                      '$postCount publication(s)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bienvenue sur KOTEYO',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Un espace pour partager, découvrir et créer du lien, '
                    'même sans connexion Internet.',
                    style: TextStyle(color: Colors.black54, height: 1.5),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF087F5B)],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.eco, color: Colors.white, size: 30),
                        SizedBox(height: 8),
                        Text(
                          'KOTEYO',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          'Partage • Découvre • Connecte-toi',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class FeedPage extends StatelessWidget {
  const FeedPage({
    super.key,
    required this.posts,
    required this.loading,
    required this.onRefresh,
    required this.onPublish,
    required this.searchQuery,
  });

  final List<Post> posts;
  final bool loading;
  final Future<void> Function() onRefresh;
  final VoidCallback onPublish;
  final String searchQuery;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 100),
        children: [
          _PublishPrompt(onTap: onPublish),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Fil d’actualité',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: koteyoDark,
                ),
              ),
              const Spacer(),
              Text(
                '${posts.length} publication(s)',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (posts.isEmpty)
            _EmptyFeed(
              searching: searchQuery.trim().isNotEmpty,
              onPublish: onPublish,
            )
          else
            ...posts.map(
              (post) => PostCard(post: post),
            ),
        ],
      ),
    );
  }
}

class _PublishPrompt extends StatelessWidget {
  const _PublishPrompt({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 17,
                ),
                decoration: BoxDecoration(
                  color: koteyoBackground,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Color(0xFFE3F8EF),
                      child: Icon(Icons.person, color: koteyoGreen),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Que veux-tu partager ?',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                    Icon(Icons.edit_outlined, color: koteyoGreen),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _PublishAction(
                    icon: Icons.image_outlined,
                    label: 'Photo',
                    onTap: onTap,
                  ),
                ),
                Expanded(
                  child: _PublishAction(
                    icon: Icons.videocam_outlined,
                    label: 'Vidéo',
                    onTap: onTap,
                  ),
                ),
                Expanded(
                  child: _PublishAction(
                    icon: Icons.send_outlined,
                    label: 'Publier',
                    onTap: onTap,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PublishAction extends StatelessWidget {
  const _PublishAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: koteyoGreen, size: 19),
      label: Text(
        label,
        style: const TextStyle(color: koteyoDark, fontSize: 12),
      ),
    );
  }
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({
    required this.searching,
    required this.onPublish,
  });

  final bool searching;
  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(Icons.public, size: 54, color: koteyoGreen),
            const SizedBox(height: 14),
            Text(
              searching ? 'Aucun résultat' : 'Ton fil commence ici',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              searching
                  ? 'Essaie un autre mot de recherche.'
                  : 'Sois parmi les premiers à partager quelque chose.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (!searching) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onPublish,
                icon: const Icon(Icons.add),
                label: const Text('Créer une publication'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) {
    const tags = [
      '#KOTEYO',
      '#Communauté',
      '#Innovation',
      '#Culture',
      '#Partage',
      '#Technologie',
    ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Découvrir',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w900,
            color: koteyoDark,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Explore les thèmes et les communautés.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Thèmes à explorer',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: tags
                      .map(
                        (tag) => Chip(
                          label: Text(tag),
                          backgroundColor: const Color(0xFFE3F8EF),
                          side: BorderSide.none,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(22),
            child: Column(
              children: [
                Icon(Icons.explore_outlined, size: 45, color: koteyoGreen),
                SizedBox(height: 12),
                Text(
                  'La découverte arrive',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 6),
                Text(
                  'Les contenus des autres utilisateurs et les communautés '
                  'seront disponibles lorsque les fonctions de réseau seront développées.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({
    super.key,
    required this.profile,
    required this.postCount,
  });

  final Profile? profile;
  final int postCount;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(26),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 45,
                    backgroundColor: Color(0xFFE3F8EF),
                    child: Icon(
                      Icons.person,
                      size: 48,
                      color: koteyoGreen,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    profile?.displayName ?? 'Utilisateur local',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '@${profile?.handle ?? 'local'}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    '$postCount publication(s)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Chip(
                    avatar: Icon(Icons.lock_outline, size: 17),
                    label: Text('Profil stocké sur cet appareil'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

