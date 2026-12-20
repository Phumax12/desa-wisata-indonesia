import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FavoriteProvider extends ChangeNotifier {
  final Set<String> _favoriteIds = {};
  String? _username;

  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  int get count => _favoriteIds.length;

  bool isFavorite(String villageId) => _favoriteIds.contains(villageId);

  Future<void> load(String username) async {
    _username = username;
    _favoriteIds.clear();
    final preferences = await SharedPreferences.getInstance();
    _favoriteIds.addAll(
      (preferences.getStringList('favorites_$username') ?? const <String>[]),
    );
    notifyListeners();
  }

  Future<void> toggle(String villageId) async {
    final username = _username;
    if (username == null) return;
    if (!_favoriteIds.add(villageId)) _favoriteIds.remove(villageId);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(
      'favorites_$username',
      _favoriteIds.toList(),
    );
    notifyListeners();
  }

  void clearAll() {
    _username = null;
    _favoriteIds.clear();
    notifyListeners();
  }
}
