import 'package:flutter/material.dart';
import '../models/tmdb_item.dart';
import '../services/tmdb_service.dart';
import 'movie_detail_screen.dart';
import 'poster.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _api = TmdbService();
  final _ctrl = TextEditingController();
  List<TmdbItem> _results = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load([String q = '']) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final r = q.trim().isEmpty ? await _api.trending() : await _api.search(q.trim());
      if (mounted) setState(() => _results = r);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _ctrl,
          textInputAction: TextInputAction.search,
          onSubmitted: _load,
          decoration: InputDecoration(
            hintText: 'Rechercher un film ou une série…',
            prefixIcon: const Icon(Icons.search),
            border: const OutlineInputBorder(),
            suffixIcon: IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _ctrl.clear();
                _load();
              },
            ),
          ),
        ),
      ),
      Expanded(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_error!, textAlign: TextAlign.center)))
                : _results.isEmpty
                    ? const Center(child: Text('Aucun résultat'))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (_, i) {
                          final m = _results[i];
                          return ListTile(
                            leading: Poster(path: m.posterPath),
                            title: Text(m.title),
                            subtitle: Text(
                                '${m.mediaType == 'tv' ? 'Série' : 'Film'}'
                                ' • ${m.releaseDate.length >= 4 ? m.releaseDate.substring(0, 4) : '—'}'
                                ' • ⭐ ${m.voteAverage.toStringAsFixed(1)}'),
                            onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        MovieDetailScreen(item: m))),
                          );
                        },
                      ),
      ),
    ]);
  }
}
