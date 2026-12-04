import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/tmdb_item.dart';
import '../models/user_movie.dart';
import '../services/auth_service.dart';
import '../services/library_service.dart';
import 'poster.dart';

class MovieDetailScreen extends StatefulWidget {
  final TmdbItem item;
  const MovieDetailScreen({super.key, required this.item});

  /// Ouvre le détail à partir d'un élément déjà enregistré.
  factory MovieDetailScreen.fromSaved(UserMovie m) => MovieDetailScreen(
        item: TmdbItem(
          id: m.tmdbId,
          mediaType: m.mediaType,
          title: m.title,
          posterPath: m.posterPath,
          overview: m.overview,
        ),
      );

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late String _status;
  double _rating = 0;
  final _review = TextEditingController();
  UserMovie? _existing;

  @override
  void initState() {
    super.initState();
    _existing = context
        .read<LibraryService>()
        .find(widget.item.id, widget.item.mediaType);
    _status = _existing?.status ?? Status.toWatch;
    _rating = _existing?.rating ?? 0;
    _review.text = _existing?.review ?? '';
  }

  @override
  void dispose() {
    _review.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final it = widget.item;
    final m = UserMovie(
      id: _existing?.id,
      userId: context.read<AuthService>().userId!,
      tmdbId: it.id,
      mediaType: it.mediaType,
      title: it.title,
      posterPath: it.posterPath,
      overview: it.overview,
      status: _status,
      rating: _rating,
      review: _review.text.trim(),
    );
    await context.read<LibraryService>().save(m);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Enregistré ✔')));
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    await context.read<LibraryService>().delete(_existing!);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.item;
    return Scaffold(
      appBar: AppBar(title: Text(it.title, overflow: TextOverflow.ellipsis)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Poster(path: it.posterPath, width: 120, height: 180),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(it.title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(it.mediaType == 'tv' ? 'Série' : 'Film'),
              if (it.releaseDate.isNotEmpty) Text('Sortie : ${it.releaseDate}'),
              if (it.voteAverage > 0)
                Text('Note TMDB : ⭐ ${it.voteAverage.toStringAsFixed(1)}'),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        Text(it.overview.isEmpty ? 'Pas de résumé disponible.' : it.overview),
        const Divider(height: 32),
        Text('Statut', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            for (final s in Status.all)
              ButtonSegment(value: s, label: Text(Status.label(s)))
          ],
          selected: {_status},
          onSelectionChanged: (v) => setState(() => _status = v.first),
        ),
        const SizedBox(height: 20),
        Text('Ma note', style: Theme.of(context).textTheme.titleMedium),
        Row(children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              icon: Icon(i <= _rating ? Icons.star : Icons.star_border,
                  color: Colors.amber),
              onPressed: () => setState(() => _rating = i.toDouble()),
            ),
        ]),
        TextField(
          controller: _review,
          maxLines: 4,
          decoration: const InputDecoration(
              labelText: 'Mon avis', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save),
          label: Text(_existing == null ? 'Ajouter à ma liste' : 'Mettre à jour'),
        ),
        if (_existing != null)
          TextButton.icon(
            onPressed: _delete,
            icon: const Icon(Icons.delete),
            label: const Text('Supprimer de ma liste'),
          ),
      ]),
    );
  }
}
