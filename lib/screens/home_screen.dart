import 'package:flutter/material.dart';
import 'package:latihan_responsi/services/theme_provider.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/anime_model.dart';
import 'detail_screen.dart';
import 'favorites_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Anime>> _future;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _future = ApiService.fetchTopAnime();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final screens = [
      _buildAnimeList(theme),
      const FavoritesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: Column(
        children: [
          // Top Card
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              shadowColor: theme.colorScheme.primary.withOpacity(0.3),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Top Anime',
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.brightness_6),
                      onPressed: () => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Konten layar
          Expanded(child: screens[_index]),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        height: 68,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: "Home"),
          NavigationDestination(icon: Icon(Icons.favorite), label: "Favorites"),
          NavigationDestination(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _buildAnimeList(ThemeData theme) {
    return FutureBuilder<List<Anime>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        final list = snap.data ?? [];
        if (list.isEmpty) return const Center(child: Text('No data'));

        return RefreshIndicator(
          onRefresh: () async {
            setState(() => _future = ApiService.fetchTopAnime());
            await _future;
          },
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final a = list[i];
              return Card(
                elevation: 4,
                shadowColor: theme.colorScheme.primary.withOpacity(0.3),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: a.imageUrl.isNotEmpty
                        ? Image.network(a.imageUrl, width: 60, fit: BoxFit.cover)
                        : const SizedBox(width: 60, child: Icon(Icons.image_not_supported)),
                  ),
                  title: Text(a.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  subtitle: Text('Score: ${a.score?.toString() ?? '-'}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailScreen(anime: a)),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
