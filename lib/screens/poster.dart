import 'package:flutter/material.dart';
import '../services/tmdb_service.dart';

class Poster extends StatelessWidget {
  final String? path;
  final double width;
  final double height;
  const Poster({super.key, this.path, this.width = 56, this.height = 84});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: Colors.black26,
      child: const Icon(Icons.movie),
    );
    if (path == null) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        '${TmdbService.imgBase}$path',
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      ),
    );
  }
}
