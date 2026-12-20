import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/crypto_helper.dart';

class AuthProvider extends ChangeNotifier {
  String? currentUsername;
  String? fullname;

  bool get isSignedIn => currentUsername != null;

  Future<void> restoreSession() async {
    final preferences = await SharedPreferences.getInstance();
    final username = preferences.getString('current_username');
    if (username == null) return;
    final user = await CryptoHelper.findUser(username);
    if (user == null) {
      await preferences.remove('current_username');
      return;
    }
    currentUsername = user['username'] as String;
    fullname = user['fullname'] as String;
    notifyListeners();
  }

  Future<bool> signIn(String username, String password) async {
    if (!await CryptoHelper.verifyLogin(username, password)) return false;
    final user = await CryptoHelper.findUser(username);
    if (user == null) return false;
    currentUsername = user['username'] as String;
    fullname = user['fullname'] as String;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('current_username', currentUsername!);
    notifyListeners();
    return true;
  }

  Future<bool> signUp(String name, String username, String password) async {
    final registered = await CryptoHelper.registerUser(
      fullname: name,
      username: username,
      password: password,
    );
    if (!registered) return false;
    return signIn(username, password);
  }

  Future<void> updateName(String newName) async {
    final username = currentUsername;
    if (username == null) return;
    await CryptoHelper.updateName(username, newName);
    fullname = newName.trim();
    notifyListeners();
  }

  Future<void> signOut() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove('current_username');
    currentUsername = null;
    fullname = null;
    notifyListeners();
  }
}
