/// Data model for a single note.
///
/// The JSON shape is deliberately identical to the browser extension's
/// `ud_notes_v1` payload, so notes exported from Chrome/Firefox import
/// straight into the app on any platform.
class NoteSource {
  final String url;
  final String title;

  const NoteSource({this.url = '', this.title = ''});

  bool get isEmpty => url.isEmpty && title.isEmpty;

  Map<String, dynamic> toJson() => {'url': url, 'title': title};

  factory NoteSource.fromJson(Map<String, dynamic> json) => NoteSource(
        url: (json['url'] as String?) ?? '',
        title: (json['title'] as String?) ?? '',
      );
}

class Note {
  final String id;
  final String text;
  final bool done;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final NoteSource? source;

  const Note({
    required this.id,
    required this.text,
    required this.done,
    required this.createdAt,
    this.updatedAt,
    this.source,
  });

  Note copyWith({String? text, bool? done, NoteSource? source}) => Note(
        id: id,
        text: text ?? this.text,
        done: done ?? this.done,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
        source: source ?? this.source,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'done': done,
        'createdAt': createdAt.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
        if (source != null && !source!.isEmpty) 'source': source!.toJson(),
      };

  /// Tolerant parser: notes may come from the app itself, from the browser
  /// extension, or from a hand-edited JSON file.
  factory Note.fromJson(Map<String, dynamic> json) {
    final rawCreated = json['createdAt'];
    final createdAt = rawCreated is String
        ? (DateTime.tryParse(rawCreated) ?? DateTime.now())
        : DateTime.now();

    final rawSource = json['source'];
    NoteSource? source;
    if (rawSource is Map) {
      source = NoteSource.fromJson(Map<String, dynamic>.from(rawSource));
    }

    return Note(
      id: (json['id'] as String?) ?? _fallbackId(createdAt),
      text: (json['text'] as String?) ?? '',
      done: (json['done'] as bool?) ?? false,
      createdAt: createdAt,
      updatedAt: json['updatedAt'] is String
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
      source: source,
    );
  }

  static String _fallbackId(DateTime t) => 'n_${t.microsecondsSinceEpoch}';
}
