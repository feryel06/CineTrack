class Status {
  static const toWatch = 'to_watch';
  static const watching = 'watching';
  static const watched = 'watched';

  static const all = [toWatch, watching, watched];

  static String label(String s) {
    switch (s) {
      case toWatch:
        return 'À voir';
      case watching:
        return 'En cours';
      case watched:
        return 'Vu';
    }
    return s;
  }
}

class UserMovie {
  final int? id;
  final int userId;
  final int tmdbId;
  final String mediaType;
  final String title;
  final String? posterPath;
  final String overview;
  final String status;
  final double rating; // 0 à 5
  final String review;

  UserMovie({
    this.id,
    required this.userId,
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.posterPath,
    this.overview = '',
    required this.status,
    this.rating = 0,
    this.review = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'user_id': userId,
        'tmdb_id': tmdbId,
        'media_type': mediaType,
        'title': title,
        'poster_path': posterPath,
        'overview': overview,
        'status': status,
        'rating': rating,
        'review': review,
      };

  factory UserMovie.fromMap(Map<String, dynamic> m) => UserMovie(
        id: m['id'],
        userId: m['user_id'],
        tmdbId: m['tmdb_id'],
        mediaType: m['media_type'],
        title: m['title'],
        posterPath: m['poster_path'],
        overview: m['overview'] ?? '',
        status: m['status'],
        rating: (m['rating'] ?? 0).toDouble(),
        review: m['review'] ?? '',
      );
}
