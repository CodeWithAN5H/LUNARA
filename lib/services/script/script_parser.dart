/// Script Studio parser: turns plain text and cue directives into an editable
/// playback timeline. The source script is never modified by this parser.

enum SegmentType { narration, pause, breathe, wait, sound, speed, repeat }

class TimelineSegment {
  TimelineSegment({
    required this.id,
    required this.type,
    required this.tag,
    required this.text,
    required this.value,
    required this.duration,
    this.speed = 0.9,
  });

  final String id;
  SegmentType type;
  String tag;
  String text;
  String value;
  double duration; // seconds
  double speed;

  bool get isNarration => type == SegmentType.narration;
  bool get hasDuration => duration > 0;

  TimelineSegment copyWith({String? text, String? value, double? duration, double? speed}) {
    return TimelineSegment(
      id: id,
      type: type,
      tag: tag,
      text: text ?? this.text,
      value: value ?? this.value,
      duration: duration ?? this.duration,
      speed: speed ?? this.speed,
    );
  }
}

class Timeline {
  Timeline({required this.segments, required this.totalDurationSeconds});

  final List<TimelineSegment> segments;
  final double totalDurationSeconds;
}

class ScriptParser {
  static final RegExp _tagPattern = RegExp(
    r'^\[(PAUSE|BREATHE|WAIT|REPEAT|SOUND|SPEED)\s*:\s*([^\]]+)\]$',
    caseSensitive: false,
  );

  /// Base narration speed used to estimate spoken duration.
  static const double wordsPerSecond = 2.35;

  static double parseSeconds(String value, {double fallback = 5}) {
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(value);
    if (match == null) return fallback;
    final n = double.tryParse(match.group(1)!) ?? fallback;
    if (value.toLowerCase().contains('min')) return n * 60;
    return n;
  }

  static double estimateNarrationSeconds(String text, double speed) {
    final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words == 0) return 0;
    final rate = wordsPerSecond * (speed.clamp(0.5, 1.6));
    return (words / rate).clamp(1.6, 120.0);
  }

  /// Parses [raw] into timeline segments.
  ///
  /// [expandRepeats] duplicates the previous narration for `[REPEAT: n]`.
  /// [defaultSpeed] is the base speed set by the player preferences.
  static List<TimelineSegment> parse(
    String raw, {
    double defaultSpeed = 0.9,
    bool expandRepeats = true,
  }) {
    final lines = raw.split(RegExp(r'\r?\n'));
    final segments = <TimelineSegment>[];
    double currentSpeed = defaultSpeed;
    int counter = 0;

    String nextId() => 'seg-${DateTime.now().microsecondsSinceEpoch}-${counter++}';

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        // Blank lines are interpreted as a short breath pause when between content.
        if (segments.isNotEmpty && segments.last.type != SegmentType.pause) {
          segments.add(TimelineSegment(
            id: nextId(),
            type: SegmentType.pause,
            tag: 'PAUSE',
            text: '',
            value: '3s',
            duration: 3,
            speed: currentSpeed,
          ));
        }
        continue;
      }

      final tagMatch = _tagPattern.firstMatch(line);
      if (tagMatch != null) {
        final tag = tagMatch.group(1)!.toUpperCase();
        final value = tagMatch.group(2)!.trim();
        switch (tag) {
          case 'PAUSE':
          case 'WAIT':
            final secs = parseSeconds(value, fallback: 5).clamp(0.5, 900.0);
            segments.add(TimelineSegment(
              id: nextId(),
              type: tag == 'PAUSE' ? SegmentType.pause : SegmentType.wait,
              tag: tag,
              text: '',
              value: value,
              duration: secs,
              speed: currentSpeed,
            ));
          case 'BREATHE':
            final secs = parseSeconds(value, fallback: 4).clamp(2.0, 120.0);
            segments.add(TimelineSegment(
              id: nextId(),
              type: SegmentType.breathe,
              tag: 'BREATHE',
              text: '',
              value: value,
              duration: secs,
              speed: currentSpeed,
            ));
          case 'SOUND':
            segments.add(TimelineSegment(
              id: nextId(),
              type: SegmentType.sound,
              tag: 'SOUND',
              text: '',
              value: value,
              duration: 0,
              speed: currentSpeed,
            ));
          case 'SPEED':
            final lowered = value.toLowerCase();
            if (lowered.contains('slow')) {
              currentSpeed = 0.72;
            } else if (lowered.contains('fast')) {
              currentSpeed = 1.1;
            } else {
              currentSpeed = defaultSpeed;
            }
            segments.add(TimelineSegment(
              id: nextId(),
              type: SegmentType.speed,
              tag: 'SPEED',
              text: '',
              value: value,
              duration: 0,
              speed: currentSpeed,
            ));
          case 'REPEAT':
            final count = parseSeconds(value, fallback: 2).round().clamp(1, 20);
            segments.add(TimelineSegment(
              id: nextId(),
              type: SegmentType.repeat,
              tag: 'REPEAT',
              text: '',
              value: value,
              duration: 0,
              speed: currentSpeed,
            ));
            if (expandRepeats) {
              // Find the last narration segment and repeat it [count] times in total.
              TimelineSegment? previous;
              for (int i = segments.length - 2; i >= 0; i--) {
                if (segments[i].isNarration) {
                  previous = segments[i];
                  break;
                }
              }
              if (previous != null) {
                final repeats = (count - 1).clamp(0, 19);
                for (int r = 0; r < repeats; r++) {
                  segments.add(TimelineSegment(
                    id: nextId(),
                    type: SegmentType.narration,
                    tag: 'NARRATE',
                    text: previous.text,
                    value: previous.value,
                    duration: previous.duration,
                    speed: previous.speed,
                  ));
                }
              }
            }
        }
        continue;
      }

      // Ordinary line: automatic interpretation as narration.
      var duration = estimateNarrationSeconds(line, currentSpeed);
      if (line.endsWith('...') || line.endsWith('…')) {
        duration += 1.2;
      }
      segments.add(TimelineSegment(
        id: nextId(),
        type: SegmentType.narration,
        tag: 'NARRATE',
        text: line,
        value: '${duration.ceil()}s',
        duration: duration,
        speed: currentSpeed,
      ));
      // Gentle automatic pause after sentence-ending punctuation.
      if (line.endsWith('.') || line.endsWith('?') || line.endsWith('!')) {
        segments.add(TimelineSegment(
          id: nextId(),
          type: SegmentType.pause,
          tag: 'PAUSE',
          text: '',
          value: '2s',
          duration: 1.5,
          speed: currentSpeed,
        ));
      }
    }

    // Remove a trailing automatic pause.
    if (segments.isNotEmpty && segments.last.type == SegmentType.pause && segments.last.text.isEmpty) {
      segments.removeLast();
    }
    return segments;
  }

  static Timeline build(
    List<TimelineSegment> segments, {
    double minimumSeconds = 0,
  }) {
    final sum = segments.fold<double>(0, (acc, s) => acc + s.duration);
    return Timeline(segments: segments, totalDurationSeconds: sum < minimumSeconds ? minimumSeconds : sum);
  }

  /// Serialises segments back to editable script text.
  static String serialize(List<TimelineSegment> segments) {
    final lines = <String>[];
    for (final seg in segments) {
      switch (seg.type) {
        case SegmentType.narration:
          lines.add(seg.text);
        case SegmentType.pause:
        case SegmentType.wait:
        case SegmentType.breathe:
        case SegmentType.sound:
        case SegmentType.repeat:
          lines.add('[${seg.tag}: ${seg.value}]');
        case SegmentType.speed:
          lines.add('[${seg.tag}: ${seg.value}]');
      }
    }
    return lines.join('\n');
  }

  static String formatTime(double seconds) {
    final total = seconds.isFinite ? seconds.clamp(0, 360000).toInt() : 0;
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
