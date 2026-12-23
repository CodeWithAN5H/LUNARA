import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/content/content_library.dart';
import '../data/models/models.dart';
import '../data/repositories/lunara_repository.dart';
import '../services/audio/audio_engine.dart';
import '../services/audio/session_player_controller.dart';
import '../services/narration/android_tts_provider.dart';
import '../services/narration/narration_provider.dart';
import '../services/notifications/reminder_service.dart';
import '../services/platform/playback_service_bridge.dart';

final repositoryProvider = Provider<LunaraRepository>((ref) {
  final repo = LunaraRepository();
  ref.onDispose(repo.dispose);
  return repo;
});

final androidTtsProvider = Provider<AndroidTtsProvider>((ref) {
  final provider = AndroidTtsProvider();
  ref.onDispose(provider.dispose);
  return provider;
});

/// The UI and player depend on the abstraction, not the concrete engine.
final narrationProvider = Provider<NarrationProvider>((ref) => ref.watch(androidTtsProvider));

final audioEngineProvider = Provider<AudioEngine>((ref) {
  final engine = AudioEngine();
  ref.onDispose(engine.dispose);
  return engine;
});

final playbackBridgeProvider = Provider<PlaybackServiceBridge>((ref) => PlaybackServiceBridge());

final reminderServiceProvider = Provider<ReminderService>((ref) => ReminderService());

final voicePackProvider = Provider<VoicePackProvider>((ref) => const UnavailableNeuralVoicePacks());

final playerControllerProvider = Provider<SessionPlayerController>((ref) {
  final controller = SessionPlayerController(
    repository: ref.watch(repositoryProvider),
    tts: ref.watch(narrationProvider),
    audio: ref.watch(audioEngineProvider),
    bridge: ref.watch(playbackBridgeProvider),
  );
  ref.onDispose(controller.dispose);
  return controller;
});

/// Initializes local database, preferences, audio, narration engine and
/// notification service in parallel. Used by the Live Intro.
final bootstrapProvider = FutureProvider<void>((ref) async {
  final repo = ref.watch(repositoryProvider);
  final tts = ref.watch(androidTtsProvider);
  final audio = ref.watch(audioEngineProvider);
  final reminders = ref.watch(reminderServiceProvider);
  final player = ref.watch(playerControllerProvider);

  await Future.wait([
    repo.init(),
    tts.initialize(),
    audio.initialize(),
    reminders.initialize(),
  ]);

  await player.initialize();

  if (repo.selectedVoiceId.isNotEmpty) {
    await tts.selectVoiceById(repo.selectedVoiceId);
  }
  if (tts.selectedVoice == null) {
    await tts.ensureDefaultForLanguage(repo.language);
  }
  if (tts.selectedVoice != null && repo.selectedVoiceId.isEmpty) {
    await repo.setSelectedVoice(tts.selectedVoice!.id, tts.selectedVoice!.name);
  }

  if (repo.remindersEnabled && repo.reminderTitle.isNotEmpty) {
    await reminders.scheduleDaily(
      hour: repo.reminderHour,
      minute: repo.reminderMinute,
      title: repo.reminderTitle,
      body: repo.reminderBody,
    );
  }
});

enum ShellTab { home, explore, create, saved, profile }

class ShellTabController extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.home;

  void select(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabController, ShellTab>(ShellTabController.new);

/// Draft passed from Saved → Script Studio (e.g. "Open in Studio").
class StudioDraft {
  const StudioDraft({this.title = '', this.script = '', this.revision = 0});
  final String title;
  final String script;
  final int revision;
}

class StudioDraftController extends Notifier<StudioDraft> {
  @override
  StudioDraft build() => const StudioDraft();

  void load({required String title, required String script}) {
    state = StudioDraft(title: title, script: script, revision: state.revision + 1);
  }
}

final studioDraftProvider = NotifierProvider<StudioDraftController, StudioDraft>(StudioDraftController.new);

// ---------------------------------------------------------------------------
// Playback request builders
// ---------------------------------------------------------------------------

PlaybackRequest playbackFromContentSession(
  ContentSession session, {
  required bool hindi,
  required double speed,
  required String categoryLabel,
  String? voiceId,
}) {
  return PlaybackRequest(
    id: session.id,
    title: session.title(hindi),
    category: categoryLabel,
    description: session.description(hindi),
    background: session.background,
    ambienceAsset: session.ambienceAsset,
    musicAsset: session.musicAsset,
    script: ContentLibrary.scriptForLines(session.lines(hindi)),
    totalSeconds: session.durationMin * 60,
    voiceSpeed: speed,
    voiceId: voiceId,
    ambienceLabel: session.ambience(hindi),
  );
}

PlaybackRequest playbackFromVisualization(
  VisualizationItem item, {
  required bool hindi,
  required double speed,
  required String categoryLabel,
  required String typeLabel,
  String? scriptOverride,
  int? durationMinOverride,
  String? titleOverride,
  String? backgroundOverride,
  String? voiceId,
}) {
  final lines = scriptOverride != null && scriptOverride.trim().isNotEmpty
      ? [scriptOverride.trim()]
      : item.lines(hindi);
  return PlaybackRequest(
    id: '${item.id}-${DateTime.now().millisecondsSinceEpoch}',
    title: titleOverride ?? item.title(hindi),
    category: categoryLabel,
    description: typeLabel,
    background: backgroundOverride ?? item.background,
    ambienceAsset: ContentLibrary.ambOcean,
    musicAsset: ContentLibrary.musicNight,
    script: ContentLibrary.scriptForLines(lines),
    totalSeconds: (durationMinOverride ?? item.durationMin) * 60,
    voiceSpeed: speed,
    voiceId: voiceId,
  );
}

PlaybackRequest playbackFromCustomSession(
  CustomSession session, {
  required String categoryLabel,
}) {
  return PlaybackRequest(
    id: session.id,
    title: session.title,
    category: categoryLabel,
    description: session.description,
    background: session.backgroundAsset,
    ambienceAsset: session.ambienceAsset,
    musicAsset: session.musicAsset,
    script: session.script,
    totalSeconds: 0,
    voiceSpeed: session.speed,
    voiceId: session.voiceId.isEmpty ? null : session.voiceId,
    isCustom: true,
  );
}
