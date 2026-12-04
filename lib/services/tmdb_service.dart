import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/tmdb_item.dart';

class TmdbService {
  /// ⚠️ Remplacez par votre clé API TMDB (themoviedb.org > Paramètres > API).
  static const apiKey = 'ea48d6d00d346dea589ad20280ad1c77';

  static const _base = 'https://api.themoviedb.org/3';
  static const imgBase = 'https://image.tmdb.org/t/p/w500';

  Future<List<TmdbItem>> _get(String path, [Map<String, String> q = const {}]) async {
    final uri = Uri.parse('$_base$path').replace(queryParameters: {
      'api_key': apiKey,
      'language': 'fr-FR',
      ...q,
    });
    final res = await http.get(uri).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw Exception('Erreur API (${res.statusCode}). Vérifiez votre clé TMDB.');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return (data['results'] as List)
        .map((e) => TmdbItem.fromJson(e))
        .where((e) => e.mediaType == 'movie' || e.mediaType == 'tv')
        .toList();
  }

  Future<List<TmdbItem>> trending() => _get('/trending/all/week');

  Future<List<TmdbItem>> search(String query) =>
      _get('/search/multi', {'query': query});
}
