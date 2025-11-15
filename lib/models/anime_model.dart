class Anime {
  final int id;
  final String title;
  final String imageUrl;
  final double? score;
  final String synopsis;
  final List<String> genres;

  Anime({
    required this.id,
    required this.title,
    required this.imageUrl,
    this.score,
    required this.synopsis,
    required this.genres,
  });

  factory Anime.fromJson(Map<String, dynamic> j) {
    final images = (j['images'] is Map) ? j['images'] as Map : {};
    final jpg = (images['jpg'] is Map) ? images['jpg'] as Map : {};
    final rawGenres = j['genres'] as List<dynamic>?;
    final genres = (rawGenres ?? []).map((g) {
      if (g is Map && g['name'] != null) return g['name'].toString();
      return g?.toString() ?? '';
    }).where((s) => s.isNotEmpty).toList();

    return Anime(
      id: (j['mal_id'] is int) ? j['mal_id'] as int : (int.tryParse(j['mal_id']?.toString() ?? '') ?? 0),
      title: j['title']?.toString() ?? '',
      imageUrl: jpg['image_url']?.toString() ?? '',
      score: j['score'] != null ? (j['score'] is num ? (j['score'] as num).toDouble() : double.tryParse(j['score'].toString())) : null,
      synopsis: j['synopsis']?.toString() ?? '',
      genres: genres,
    );
  }
}
