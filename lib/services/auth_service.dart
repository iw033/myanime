import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AuthResult { success, wrongCredentials, usernameTaken }

/// Sign up / log in / log out with shared_preferences.
/// WARNING: storing passwords like this is NOT safe. Practice only!
/// It is a ChangeNotifier only so GoRouter can re-run its redirect.
class AuthService extends ChangeNotifier {
  AuthService._();
  static final AuthService instance = AuthService._();

  static const _accountsKey = 'accounts';
  static const _currentUserKey = 'current_user';

  late SharedPreferences _prefs;
  String? _currentUser;

  String? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;

  /// Call once in main() before runApp.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _currentUser = _prefs.getString(_currentUserKey);
  }

  String _normalize(String username) => username.trim().toLowerCase();

  Map<String, String> _readAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map((k, v) => MapEntry(k.toString(), v.toString()));
      }
    } catch (_) {}
    return {};
  }

  Future<AuthResult> signUp(String username, String password) async {
    final name = _normalize(username);
    final accounts = _readAccounts();
    if (accounts.containsKey(name)) return AuthResult.usernameTaken;
    accounts[name] = password;
    await _prefs.setString(_accountsKey, jsonEncode(accounts));
    return AuthResult.success;
  }

  Future<AuthResult> logIn(String username, String password) async {
    final name = _normalize(username);
    final accounts = _readAccounts();
    if (accounts[name] != password) return AuthResult.wrongCredentials;
    await _prefs.setString(_currentUserKey, name);
    _currentUser = name;
    notifyListeners();
    return AuthResult.success;
  }

  Future<void> logout() async {
    await _prefs.remove(_currentUserKey);
    _currentUser = null;
    notifyListeners();
  }
}
