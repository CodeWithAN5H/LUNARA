/// Core data models used across LUNARA.

class ContentSession {
  const ContentSession({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.descriptionEn,
    required this.descriptionHi,
    required this.category,
    required this.durationMin,
    required this.background,
    required this.ambienceAsset,
    required this.musicAsset,
    required this.ambienceEn,
    required this.ambienceHi,
    required this.linesEn,
    required this.linesHi,
    this.illustration,
    this.tags = const [],
  });

  final String id;
  final String titleEn;
  final String titleHi;
  final String descriptionEn;
  final String descriptionHi;

  /// Category id: sleep, meditation, mindfulness, breathing, stress, relaxation,
  /// visualization, manifestation, affirmations, gratitude.
  final String category;
  final int durationMin;
  final String background;
  final String ambienceAsset;
  final String musicAsset;
  final String ambienceEn;
  final String ambienceHi;
  final List<String> linesEn;
  final List<String> linesHi;
  final String? illustration;
  final List<String> tags;

  String title(bool hindi) => hindi ? titleHi : titleEn;
  String description(bool hindi) => hindi ? descriptionHi : descriptionEn;
  String ambience(bool hindi) => hindi ? ambienceHi : ambienceEn;
  List<String> lines(bool hindi) => hindi ? linesHi : linesEn;
}

class VisualizationItem {
  const VisualizationItem({
    required this.id,
    required this.typeKey,
    required this.titleEn,
    required this.titleHi,
    required this.durationMin,
    required this.background,
    required this.illustration,
    required this.promptEn,
    required this.promptHi,
    required this.linesEn,
    required this.linesHi,
  });

  final String id;
  final String typeKey; // typeFutureSelf, typeGoal, typeDreamLife, typeGuidedImagery
  final String titleEn;
  final String titleHi;
  final int durationMin;
  final String background;
  final String illustration;
  final String promptEn;
  final String promptHi;
  final List<String> linesEn;
  final List<String> linesHi;

  String title(bool hindi) => hindi ? titleHi : titleEn;
  String prompt(bool hindi) => hindi ? promptHi : promptEn;
  List<String> lines(bool hindi) => hindi ? linesHi : linesEn;
}

class AffirmationItem {
  const AffirmationItem({
    required this.id,
    required this.collectionKey,
    required this.en,
    required this.hi,
  });

  final String id;
  final String collectionKey;
  final String en;
  final String hi;

  String text(bool hindi) => hindi ? hi : en;
}

class MoodItem {
  const MoodItem({required this.id, required this.glyph, required this.labelKey, required this.category});
  final String id;
  final String glyph;
  final String labelKey;
  final String category;
}

class CustomSession {
  CustomSession({
    required this.id,
    required this.title,
    required this.description,
    required this.script,
    required this.voiceId,
    required this.speed,
    required this.ambienceAsset,
    required this.musicAsset,
    required this.backgroundAsset,
    required this.durationMin,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String script;
  final String voiceId;
  final double speed;
  final String ambienceAsset;
  final String musicAsset;
  final String backgroundAsset;
  final int durationMin;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'script': script,
        'voice_id': voiceId,
        'speed': speed,
        'ambience': ambienceAsset,
        'music': musicAsset,
        'background': backgroundAsset,
        'duration_min': durationMin,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory CustomSession.fromMap(Map<String, Object?> m) => CustomSession(
        id: m['id'] as String,
        title: m['title'] as String,
        description: (m['description'] as String?) ?? '',
        script: (m['script'] as String?) ?? '',
        voiceId: (m['voice_id'] as String?) ?? '',
        speed: ((m['speed'] as num?) ?? 0.9).toDouble(),
        ambienceAsset: (m['ambience'] as String?) ?? '',
        musicAsset: (m['music'] as String?) ?? '',
        backgroundAsset: (m['background'] as String?) ?? 'assets/ui/backgrounds/midnight-dreamscape.svg',
        durationMin: (m['duration_min'] as int?) ?? 5,
        createdAt: DateTime.fromMillisecondsSinceEpoch((m['created_at'] as int?) ?? 0),
      );
}

class ImportedScript {
  ImportedScript({
    required this.id,
    required this.title,
    required this.fileName,
    required this.originalPath,
    required this.extractedText,
    required this.segments,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String fileName;
  final String originalPath;
  final String extractedText;
  final int segments;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'file_name': fileName,
        'original_path': originalPath,
        'extracted_text': extractedText,
        'segments': segments,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory ImportedScript.fromMap(Map<String, Object?> m) => ImportedScript(
        id: m['id'] as String,
        title: (m['title'] as String?) ?? '',
        fileName: (m['file_name'] as String?) ?? '',
        originalPath: (m['original_path'] as String?) ?? '',
        extractedText: (m['extracted_text'] as String?) ?? '',
        segments: (m['segments'] as int?) ?? 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch((m['created_at'] as int?) ?? 0),
      );
}

class HistoryEntry {
  HistoryEntry({
    required this.id,
    required this.sessionId,
    required this.title,
    required this.category,
    required this.seconds,
    required this.completed,
    required this.playedAt,
  });

  final int id;
  final String sessionId;
  final String title;
  final String category;
  final int seconds;
  final bool completed;
  final DateTime playedAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'session_id': sessionId,
        'title': title,
        'category': category,
        'seconds': seconds,
        'completed': completed ? 1 : 0,
        'played_at': playedAt.millisecondsSinceEpoch,
      };

  factory HistoryEntry.fromMap(Map<String, Object?> m) => HistoryEntry(
        id: (m['id'] as int?) ?? 0,
        sessionId: (m['session_id'] as String?) ?? '',
        title: (m['title'] as String?) ?? '',
        category: (m['category'] as String?) ?? '',
        seconds: (m['seconds'] as int?) ?? 0,
        completed: ((m['completed'] as int?) ?? 0) == 1,
        playedAt: DateTime.fromMillisecondsSinceEpoch((m['played_at'] as int?) ?? 0),
      );
}

class GratitudeNote {
  GratitudeNote({required this.id, required this.text, required this.createdAt});
  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'text': text,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory GratitudeNote.fromMap(Map<String, Object?> m) => GratitudeNote(
        id: m['id'] as String,
        text: (m['text'] as String?) ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch((m['created_at'] as int?) ?? 0),
      );
}

class PersonalAffirmation {
  PersonalAffirmation({required this.id, required this.text, required this.createdAt});
  final String id;
  final String text;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'text': text,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory PersonalAffirmation.fromMap(Map<String, Object?> m) => PersonalAffirmation(
        id: m['id'] as String,
        text: (m['text'] as String?) ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch((m['created_at'] as int?) ?? 0),
      );
}

/// A request to open a session in the player. Works for built-in content,
/// visualizations, Script Studio previews and saved custom sessions.
class PlaybackRequest {
  PlaybackRequest({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.background,
    required this.ambienceAsset,
    required this.musicAsset,
    required this.script,
    required this.totalSeconds,
    this.voiceSpeed = 0.9,
    this.voiceId,
    this.isCustom = false,
    this.ambienceLabel = '',
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final String background;
  final String ambienceAsset;
  final String musicAsset;
  final String script;
  final int totalSeconds;
  final double voiceSpeed;
  final String? voiceId;
  final bool isCustom;
  final String ambienceLabel;
}
