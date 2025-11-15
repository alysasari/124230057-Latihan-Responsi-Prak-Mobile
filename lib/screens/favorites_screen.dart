import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/anime_model.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<int> favIds = [];
  List<Anime> all = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);

    final prefs = await SharedPreferences.getInstance();
    favIds = (prefs.getStringList('favorites') ?? [])
        .map((e) => int.tryParse(e) ?? 0)
        .where((e) => e != 0)
        .toList();

    all = await ApiService.fetchTopAnime();

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favs = all.where((a) => favIds.contains(a.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : favs.isEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border, size: 80, color: theme.colorScheme.primary.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    Text('No favorites', style: theme.textTheme.titleMedium),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: favs.length,
                  itemBuilder: (ctx, i) {
                    final a = favs[i];
                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: a.imageUrl.isNotEmpty
                              ? Image.network(a.imageUrl, width: 60, fit: BoxFit.cover)
                              : const SizedBox(width: 60, child: Icon(Icons.image_not_supported)),
                        ),
                        title: Text(
                          a.title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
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
  }
}
