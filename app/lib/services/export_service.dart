import 'dart:convert';

import '../models/note.dart';

/// JSON import / export.
///
/// Deliberately file-picker free: the payload is shown as selectable text and
/// copied to the clipboard, so the same code path works on Android, iOS,
/// Windows, macOS, Linux and Web without a single extra plugin.
class ExportService {
  static const String format = 'universal-dev';
  static const int version = 1;

  static String encode(List<Note> notes) {
    final payload = <String, dynamic>{
      'app': 'Universal Dev',
      'format': format,
      'version': version,
      'developer': 'Tanzir Ahmed',
      'support': 'https://www.supportkori.com/tanzirahmed',
      'exportedAt': DateTime.now().toIso8601String(),
      'notes': notes.map((n) => n.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Accepts the full export object, a bare list, or a single note object.
  /// Throws [FormatException] with a readable message on bad input.
  static List<Note> decode(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('খালি — কিছু পেস্ট করো নি।');
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(trimmed);
    } catch (e) {
      throw const FormatException('বৈধ JSON না।');
    }

    dynamic list;
    if (decoded is Map) {
      list = decoded['notes'] ?? decoded['items'] ?? decoded;
    } else {
      list = decoded;
    }

    if (list is Map) list = [list];
    if (list is! List) {
      throw const FormatException('নোটের তালিকা পাওয়া যায়নি।');
    }

    final notes = <Note>[];
    for (final item in list) {
      if (item is! Map) continue;
      final note = Note.fromJson(Map<String, dynamic>.from(item));
      if (note.text.trim().isEmpty) continue;
      notes.add(note);
    }

    if (notes.isEmpty) {
      throw const FormatException('কোনো বৈধ নোট পাওয়া যায়নি।');
    }
    return notes;
  }

  /// Merges imported notes with existing ones, de-duplicating by id.
  static List<Note> merge(List<Note> existing, List<Note> incoming) {
    final byId = <String, Note>{for (final n in existing) n.id: n};
    for (final n in incoming) {
      byId.putIfAbsent(n.id, () => n);
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return merged;
  }
}
