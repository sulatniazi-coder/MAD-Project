import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/report.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _usersKey = 'findit_users';
  static const _sessionKey = 'findit_session';
  static const _reportsKey = 'findit_reports';

  /// Logged-in user (name + email), kept in memory and in storage.
  Map<String, dynamic>? currentUser;

  String _hash(String p) => sha256.convert(utf8.encode(p)).toString();

  // ---------- USERS ----------
  Future<List<Map<String, dynamic>>> _getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_usersKey);
    if (saved == null) return [];
    return (jsonDecode(saved) as List)
        .map((u) => Map<String, dynamic>.from(u))
        .toList();
  }

  Future<String?> registerUser(String name, String email, String password) async {
    final e = email.trim().toLowerCase();
    final users = await _getUsers();
    if (e.isEmpty || password.isEmpty || name.trim().isEmpty) {
      return 'Please fill in all fields.';
    }
    if (users.any((u) => u['email'] == e)) {
      return 'An account with this email already exists.';
    }
    users.add({'name': name.trim(), 'email': e, 'passwordHash': _hash(password)});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    return null;
  }

  Future<Map<String, dynamic>?> loginUser(String email, String password) async {
    final e = email.trim().toLowerCase();
    for (final u in await _getUsers()) {
      if (u['email'] == e && u['passwordHash'] == _hash(password)) {
        final user = {'name': u['name'], 'email': u['email']};
        currentUser = user;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_sessionKey, jsonEncode(user));
        return user;
      }
    }
    return null;
  }

  Future<bool> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_sessionKey);
    if (s == null) return false;
    currentUser = Map<String, dynamic>.from(jsonDecode(s));
    return true;
  }

  Future<void> logout() async {
    currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // ---------- REPORTS ----------
  Future<List<Report>> getReports() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_reportsKey);
    if (saved == null) return [];
    final list = (jsonDecode(saved) as List)
        .map((r) => Report.fromMap(Map<String, dynamic>.from(r)))
        .toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> _saveReports(List<Report> reports) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _reportsKey, jsonEncode(reports.map((r) => r.toMap()).toList()));
  }

  Future<void> addReport(Report r) async {
    final all = await getReports();
    all.add(r);
    await _saveReports(all);
  }

  Future<void> updateReport(Report r) async {
    final all = await getReports();
    final i = all.indexWhere((x) => x.id == r.id);
    if (i != -1) all[i] = r;
    await _saveReports(all);
  }

  Future<void> deleteReport(String id) async {
    final all = await getReports();
    all.removeWhere((x) => x.id == id);
    await _saveReports(all);
  }
}
