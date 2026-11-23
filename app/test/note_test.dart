import 'package:flutter_test/flutter_test.dart';
import 'package:universal_dev/models/note.dart';

void main() {
  group('Note', () {
    test('JSON round-trip preserves every field', () {
      final original = Note(
        id: 'abc-1',
        text: 'দুধ কিনতে হবে',
        done: true,
        createdAt: DateTime.parse('2026-11-23T09:30:00.000Z'),
        source: const NoteSource(
          url: 'https://example.com/a',
          title: 'Example',
        ),
      );

      final restored = Note.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.text, original.text);
      expect(restored.done, original.done);
      expect(restored.createdAt, original.createdAt);
      expect(restored.source?.url, 'https://example.com/a');
      expect(restored.source?.title, 'Example');
    });

    test('fromJson tolerates missing optional fields', () {
      final restored = Note.fromJson({'text': 'hi'});

      expect(restored.text, 'hi');
      expect(restored.done, isFalse);
      expect(restored.source, isNull);
      expect(restored.id, isNotEmpty);
    });

    test('fromJson survives a broken createdAt', () {
      final restored = Note.fromJson({
        'id': 'x',
        'text': 'y',
        'createdAt': 'not-a-date',
      });

      expect(restored.createdAt, isA<DateTime>());
    });

    test('copyWith keeps identity and stamps updatedAt', () {
      final base = Note(
        id: 'same',
        text: 'a',
        done: false,
        createdAt: DateTime.parse('2026-01-01T00:00:00.000Z'),
      );

      final changed = base.copyWith(done: true, text: 'b');

      expect(changed.id, base.id);
      expect(changed.createdAt, base.createdAt);
      expect(changed.text, 'b');
      expect(changed.done, isTrue);
      expect(changed.updatedAt, isNotNull);
    });

    test('empty source is omitted from JSON', () {
      final note = Note(
        id: '1',
        text: 't',
        done: false,
        createdAt: DateTime.now(),
        source: const NoteSource(),
      );

      expect(note.toJson().containsKey('source'), isFalse);
    });
  });
}
