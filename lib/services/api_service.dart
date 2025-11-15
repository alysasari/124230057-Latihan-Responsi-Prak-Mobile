import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/anime_model.dart';

class ApiService {
  static const String base = 'https://api.jikan.moe/v4/top/anime';

  static Future<List<Anime>> fetchTopAnime() async {
    try {
      final resp = await http.get(Uri.parse(base)).timeout(const Duration(seconds: 10));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data == null) return [];
        if (data['data'] == null || data['data'] is! List) return [];
        final list = data['data'] as List<dynamic>;
        return list.map((e) => Anime.fromJson(e as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } catch (e) {
      // print supaya bisa debug tetapi tidak crash
      debugPrint('API error: $e');
      return [];
    }
  }
}
