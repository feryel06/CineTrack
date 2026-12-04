import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;
import '../models/user_movie.dart';
import 'db_helper.dart';

/// CRUD des films/séries de l'utilisateur connecté.
class LibraryService extends ChangeNotifier {
  List<UserMovie> items = [];
  int? _userId;

  Future<void> load(int userId) async {
    _userId = userId;
    final db = await DbHelper.instance.db;
    final rows = await db.query('user_movies',
        where: 'user_id = ?', whereArgs: [userId], orderBy: 'id DESC');
    items = rows.map(UserMovie.fromMap).toList();
    notifyListeners();
  }

  void clear() {
    items = [];
    _userId = null;
    notifyListeners();
  }

  UserMovie? find(int tmdbId, String mediaType) {
    for (final m in items) {
      if (m.tmdbId == tmdbId && m.mediaType == mediaType) return m;
    }
    return null;
  }

  List<UserMovie> byStatus(String? status) =>
      status == null ? items : items.where((m) => m.status == status).toList();

  // CREATE / UPDATE
  Future<void> save(UserMovie m) async {
    final db = await DbHelper.instance.db;
    await db.insert('user_movies', m.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
    await load(_userId!);
  }

  // DELETE
  Future<void> delete(UserMovie m) async {
    final db = await DbHelper.instance.db;
    await db.delete('user_movies', where: 'id = ?', whereArgs: [m.id]);
    await load(_userId!);
  }
}
