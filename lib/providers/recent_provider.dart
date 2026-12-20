import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentProvider extends ChangeNotifier {
  List<String> recentIds = [];

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    recentIds = preferences.getStringList('recent_villages') ?? [];
    notifyListeners();
  }

  Future<void> add(String villageId) async {
    recentIds.remove(villageId);
    recentIds.insert(0, villageId);
    if (recentIds.length > 10) recentIds = recentIds.take(10).toList();
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList('recent_villages', recentIds);
    notifyListeners();
  }
}
