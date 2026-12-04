import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_movie.dart';
import '../services/library_service.dart';
import 'movie_detail_screen.dart';
import 'poster.dart';

class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tabs = <String?>[null, ...Status.all];
    return DefaultTabController(
      length: tabs.length,
      child: Column(children: [
        TabBar(tabs: [
          for (final t in tabs) Tab(text: t == null ? 'Tous' : Status.label(t))
        ]),
        Expanded(
          child: TabBarView(children: [
            for (final t in tabs) _ListView(status: t),
          ]),
        ),
      ]),
    );
  }
}

class _ListView extends StatelessWidget {
  final String? status;
  const _ListView({this.status});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryService>();
    final list = lib.byStatus(status);
    if (list.isEmpty) {
      return const Center(child: Text('Aucun élément dans cette liste.'));
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (_, i) {
        final m = list[i];
        return Dismissible(
          key: ValueKey('${m.id}'),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete),
          ),
          onDismissed: (_) => lib.delete(m),
          child: ListTile(
            leading: Poster(path: m.posterPath),
            title: Text(m.title),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(Status.label(m.status)),
              if (m.rating > 0)
                Text('★' * m.rating.round() + '☆' * (5 - m.rating.round()),
                    style: const TextStyle(color: Colors.amber)),
              if (m.review.isNotEmpty)
                Text(m.review, maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
            isThreeLine: true,
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => MovieDetailScreen.fromSaved(m))),
          ),
        );
      },
    );
  }
}
