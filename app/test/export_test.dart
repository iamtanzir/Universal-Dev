import 'package:flutter_test/flutter_test.dart';
import 'package:universal_dev/models/note.dart';
import 'package:universal_dev/services/export_service.dart';

void main() {
  Note note(String id, String text, {bool done = false}) => Note(
        id: id,
        text: text,
        done: done,
        createdAt: DateTime.parse('2026-05-01T10:00:00.000Z'),
      );

  group('ExportService.encode', () {
    test('produces a payload the extension also understands', () {
      final json = ExportService.encode([note('1', 'a'), note('2', 'b')]);

      expect(json, contains('"app": "Universal Dev"'));
      expect(json, contains('"version": 1'));
      expect(json, contains('Tanzir Ahmed'));
      expect(json, contains('"notes"'));
    });
  });

  group('ExportService.decode', () {
    test('reads a full export payload', () {
      final json = ExportService.encode([note('1', 'a')]);
      final notes = ExportService.decode(json);

      expect(notes, hasLength(1));
      expect(notes.first.text, 'a');
    });

    test('reads a bare list (extension export format)', () {
      final notes = ExportService.decode(
        '[{"id":"x","text":"hello","done":false,'
        '"createdAt":"2026-01-01T00:00:00.000Z"}]',
      );

      expect(notes.single.text, 'hello');
    });

    test('reads a single note object', () {
      final notes = ExportService.decode('{"id":"x","text":"solo"}');
      expect(notes.single.text, 'solo');
    });

    test('rejects empty input', () {
      expect(
        () => ExportService.decode('   '),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects invalid JSON', () {
      expect(
        () => ExportService.decode('not json'),
        throwsA(isA<FormatException>()),
      );
    });

    test('rejects a list with no usable notes', () {
      expect(
        () => ExportService.decode('[{"id":"1","text":""}]'),
        throwsA(isA<FormatException>()),
      );
    });

    test('skips unusable entries but keeps valid ones', () {
      final notes = ExportService.decode(
        '[{"text":""},{"text":"keep me"},{"not":"a note"}]',
      );

      expect(notes, hasLength(1));
      expect(notes.single.text, 'keep me');
    });
  });

  group('ExportService.merge', () {
    test('adds new notes and keeps existing ones', () {
      final existing = [note('1', 'old')];
      final incoming = [note('1', 'duplicate id'), note('2', 'new')];

      final merged = ExportService.merge(existing, incoming);

      expect(merged, hasLength(2));
      expect(merged.firstWhere((n) => n.id == '1').text, 'old');
      expect(merged.firstWhere((n) => n.id == '2').text, 'new');
    });

    test('sorts newest first', () {
      final old = Note(
        id: 'old',
        text: 'old',
        done: false,
        createdAt: DateTime.parse('2020-01-01T00:00:00.000Z'),
      );
      final recent = Note(
        id: 'new',
        text: 'new',
        done: false,
        createdAt: DateTime.parse('2026-01-01T00:00:00.000Z'),
      );

      final merged = ExportService.merge([old], [recent]);

      expect(merged.first.id, 'new');
      expect(merged.last.id, 'old');
    });
  });
}
