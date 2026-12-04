import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db_helper.dart';

/// Authentification locale : SQLite (comptes) + SharedPreferences (session).
class AuthService extends ChangeNotifier {
  int? userId;
  String? email;
  bool initialized = false;

  bool get isLoggedIn => userId != null;

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  /// Vérifie la session au démarrage.
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt('user_id');
    if (id != null) {
      final db = await DbHelper.instance.db;
      final rows = await db.query('users', where: 'id = ?', whereArgs: [id]);
      if (rows.isNotEmpty) {
        userId = id;
        email = rows.first['email'] as String;
      } else {
        await prefs.remove('user_id');
      }
    }
    initialized = true;
    notifyListeners();
  }

  /// Retourne null si OK, sinon un message d'erreur.
  Future<String?> register(String mail, String password) async {
    final db = await DbHelper.instance.db;
    final e = mail.trim().toLowerCase();
    final exists = await db.query('users', where: 'email = ?', whereArgs: [e]);
    if (exists.isNotEmpty) return 'Cet email est déjà utilisé.';
    await db.insert('users', {'email': e, 'password': _hash(password)});
    return null;
  }

  Future<String?> login(String mail, String password) async {
    final db = await DbHelper.instance.db;
    final e = mail.trim().toLowerCase();
    final rows = await db.query('users', where: 'email = ?', whereArgs: [e]);
    if (rows.isEmpty) return 'Utilisateur introuvable.';
    if (rows.first['password'] != _hash(password)) {
      return 'Mot de passe incorrect.';
    }
    userId = rows.first['id'] as int;
    email = e;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('user_id', userId!);
    notifyListeners();
    return null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    userId = null;
    email = null;
    notifyListeners();
  }
}
