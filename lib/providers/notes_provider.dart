import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_note.dart';

class NotesProvider extends ChangeNotifier {
  final Map<String, UserNote> _notes = {};
  String? _username;

  Map<String, UserNote> get notes => Map.unmodifiable(_notes);
  int get count => _notes.length;
  UserNote? getNote(String villageId) => _notes[villageId];

  Future<void> load(String username) async {
    _username = username;
    _notes.clear();
    final preferences = await SharedPreferences.getInstance();
    final rawNotes = preferences.getString('notes_$username');
    if (rawNotes != null) {
      final decoded = jsonDecode(rawNotes) as Map<String, dynamic>;
      for (final entry in decoded.entries) {
        _notes[entry.key] = UserNote.fromJson(
          Map<String, dynamic>.from(entry.value as Map),
        );
      }
    }
    notifyListeners();
  }

  Future<void> saveNote(String villageId, String text) async {
    if (_username == null) return;
    _notes[villageId] = UserNote(
      villageId: villageId,
      text: text.trim(),
      updatedAt: DateTime.now(),
    );
    await _persist();
  }

  Future<void> deleteNote(String villageId) async {
    if (_username == null) return;
    _notes.remove(villageId);
    await _persist();
  }

  Future<void> _persist() async {
    final username = _username;
    if (username == null) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      'notes_$username',
      jsonEncode(_notes.map((key, note) => MapEntry(key, note.toJson()))),
    );
    notifyListeners();
  }

  void clearAll() {
    _username = null;
    _notes.clear();
    notifyListeners();
  }
}
