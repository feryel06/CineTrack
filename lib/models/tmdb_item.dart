class TmdbItem {
  final int id;
  final String mediaType; // 'movie' ou 'tv'
  final String title;
  final String? posterPath;
  final String overview;
  final String releaseDate;
  final double voteAverage;

  TmdbItem({
    required this.id,
    required this.mediaType,
    required this.title,
    this.posterPath,
    this.overview = '',
    this.releaseDate = '',
    this.voteAverage = 0,
  });

  factory TmdbItem.fromJson(Map<String, dynamic> j) => TmdbItem(
        id: j['id'],
        mediaType: j['media_type'] ?? 'movie',
        title: (j['title'] ?? j['name'] ?? 'Sans titre').toString(),
        posterPath: j['poster_path'],
        overview: (j['overview'] ?? '').toString(),
        releaseDate: (j['release_date'] ?? j['first_air_date'] ?? '').toString(),
        voteAverage: (j['vote_average'] ?? 0).toDouble(),
      );
}
