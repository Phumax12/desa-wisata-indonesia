import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/seed_users.dart';

class CryptoHelper {
  static const _usersKey = 'users';
  static const _seedKey = 'demo_seeded_v1';

  static String _normalize(String username) => username.trim().toLowerCase();

  static Future<List<Map<String, dynamic>>> _readUsers() async {
    final preferences = await SharedPreferences.getInstance();
    final rawUsers = preferences.getString(_usersKey);
    if (rawUsers == null || rawUsers.isEmpty) return [];
    final decoded = jsonDecode(rawUsers) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  static Future<void> _writeUsers(List<Map<String, dynamic>> users) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_usersKey, jsonEncode(users));
  }

  static String _newSalt() {
    final random = Random.secure();
    return base64Encode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static String _hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  static Future<bool> registerUser({
    required String fullname,
    required String username,
    required String password,
  }) async {
    final normalizedUsername = _normalize(username);
    final users = await _readUsers();
    if (users.any(
      (user) => _normalize(user['username'] as String) == normalizedUsername,
    )) {
      return false;
    }
    final salt = _newSalt();
    users.add({
      'username': normalizedUsername,
      'fullname': fullname.trim(),
      'passwordHash': _hashPassword(password, salt),
      'salt': salt,
    });
    await _writeUsers(users);
    return true;
  }

  static Future<Map<String, dynamic>?> findUser(String username) async {
    final normalizedUsername = _normalize(username);
    for (final user in await _readUsers()) {
      if (_normalize(user['username'] as String) == normalizedUsername) {
        return user;
      }
    }
    return null;
  }

  static Future<bool> verifyLogin(String username, String password) async {
    final user = await findUser(username);
    if (user == null) return false;
    final storedHash = user['passwordHash'] as String;
    final candidate = _hashPassword(password, user['salt'] as String);
    if (storedHash.length != candidate.length) return false;
    var difference = 0;
    for (var index = 0; index < storedHash.length; index++) {
      difference |= storedHash.codeUnitAt(index) ^ candidate.codeUnitAt(index);
    }
    return difference == 0;
  }

  static Future<void> updateName(String username, String newName) async {
    final users = await _readUsers();
    final normalizedUsername = _normalize(username);
    final index = users.indexWhere(
      (user) => _normalize(user['username'] as String) == normalizedUsername,
    );
    if (index < 0) throw StateError('Akun tidak ditemukan.');
    users[index]['fullname'] = newName.trim();
    await _writeUsers(users);
  }

  static Future<void> seedDemoUsers() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(_seedKey) == true) return;
    for (final user in seedUsers) {
      await registerUser(
        fullname: user['fullname']!,
        username: user['username']!,
        password: user['password']!,
      );
    }
    await preferences.setBool(_seedKey, true);
  }
}
