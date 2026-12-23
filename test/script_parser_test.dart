import 'package:flutter_test/flutter_test.dart';
import 'package:lunara/services/script/script_parser.dart';

void main() {
  group('ScriptParser', () {
    test('parses directives and narration into segments', () {
      const raw = '''[SOUND: rain]
[SPEED: slow]
Welcome to this quiet pause.
[BREATHE: 4s]
Notice the weight of your hands.
[PAUSE: 10s]
[WAIT: 30s]''';
      final segments = ScriptParser.parse(raw);
      expect(segments.first.type, SegmentType.sound);
      expect(segments.first.value, 'rain');
      expect(segments[1].type, SegmentType.speed);
      expect(segments[1].speed, 0.72);
      expect(segments[2].type, SegmentType.narration);
      expect(segments[2].text, 'Welcome to this quiet pause.');
      final breathe = segments.firstWhere((s) => s.type == SegmentType.breathe);
      expect(breathe.duration, 4);
      final pause = segments.firstWhere((s) => s.type == SegmentType.pause && s.value == '10s');
      expect(pause.duration, 10);
      final wait = segments.firstWhere((s) => s.type == SegmentType.wait);
      expect(wait.duration, 30);
    });

    test('expands REPEAT directive for the previous narration', () {
      const raw = '''Breathe in stillness.
[REPEAT: 3]''';
      final segments = ScriptParser.parse(raw);
      final narrations = segments.where((s) => s.isNarration).toList();
      expect(narrations.length, 3);
      for (final n in narrations) {
        expect(n.text, 'Breathe in stillness.');
      }
    });

    test('interprets ordinary multi-sentence text without directives', () {
      const raw = '''Settle your shoulders.
Imagine a still lake.

Rest here.''';
      final segments = ScriptParser.parse(raw);
      final narrations = segments.where((s) => s.isNarration).toList();
      expect(narrations.length, 3);
      expect(segments.where((s) => s.type == SegmentType.pause).isNotEmpty, true);
      final timeline = ScriptParser.build(segments);
      expect(timeline.totalDurationSeconds, greaterThan(0));
    });

    test('build honours minimum duration', () {
      final segments = ScriptParser.parse('Breathe.');
      final timeline = ScriptParser.build(segments, minimumSeconds: 120);
      expect(timeline.totalDurationSeconds, 120);
    });

    test('serializes narration and cue segments back to script text', () {
      final segments = ScriptParser.parse('''[PAUSE: 10s]
Rest softly.
[SOUND: ocean]''');
      final text = ScriptParser.serialize(segments);
      expect(text, contains('[PAUSE: 10s]'));
      expect(text, contains('Rest softly.'));
      expect(text, contains('[SOUND: ocean]'));
    });

    test('formatTime formats mm:ss', () {
      expect(ScriptParser.formatTime(0), '00:00');
      expect(ScriptParser.formatTime(75), '01:15');
    });
  });
}
