import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';

/// Offline-first storage.
///
/// [shared_preferences] has a native implementation on Android, iOS, macOS,
/// Windows and Linux, and an IndexedDB-backed implementation on Web. Notes
/// therefore survive restarts on every target with no server and no account.
class StorageService {
  static const String notesKey = 'ud_notes_v1';
  static const String themeKey = 'ud_theme_v1';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  List<Note> readNotes() {
    final raw = _prefs.getString(notesKey);
    if (raw == null || raw.isEmpty) return <Note>[];
    try {
      final decoded = jsonDecode(raw);
      final list = decoded is Map ? decoded['notes'] : decoded;
      if (list is! List) return <Note>[];
      return list
          .whereType<Map>()
          .map((e) => Note.fromJson(Map<String, dynamic>.from(e)))
          .where((n) => n.text.trim().isNotEmpty)
          .toList(growable: true);
    } catch (_) {
      return <Note>[];
    }
  }

  Future<bool> writeNotes(List<Note> notes) {
    final raw = jsonEncode(notes.map((n) => n.toJson()).toList());
    return _prefs.setString(notesKey, raw);
  }

  String readTheme() => _prefs.getString(themeKey) ?? 'system';

  Future<bool> writeTheme(String mode) => _prefs.setString(themeKey, mode);
}
