import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/l10n_helpers.dart';
import '../data/content/content_library.dart';
import '../data/models/models.dart';
import '../data/repositories/lunara_repository.dart';
import '../l10n/generated/app_localizations.dart';
import 'providers.dart';

/// Builds a [PlaybackRequest] for a built-in session using current preferences.
PlaybackRequest buildContentRequest(WidgetRef ref, AppLocalizations l, ContentSession session, {String? titleOverride}) {
  final repo = ref.read(repositoryProvider);
  final hindi = repo.language == 'hi';
  final req = playbackFromContentSession(
    session,
    hindi: hindi,
    speed: repo.narrationSpeed,
    categoryLabel: categoryLabel(l, session.category),
    voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
  );
  if (titleOverride == null) return req;
  return PlaybackRequest(
    id: req.id,
    title: titleOverride,
    category: req.category,
    description: req.description,
    background: req.background,
    ambienceAsset: req.ambienceAsset,
    musicAsset: req.musicAsset,
    script: req.script,
    totalSeconds: req.totalSeconds,
    voiceSpeed: req.voiceSpeed,
    voiceId: req.voiceId,
    isCustom: req.isCustom,
    ambienceLabel: req.ambienceLabel,
  );
}

/// Opens a session in the player and pushes the player route (unless disabled).
Future<void> openRequest(BuildContext context, {required PlaybackRequest request, bool push = true}) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final player = container.read(playerControllerProvider);
  // Fire and forget: the player screen shows its own preparation state.
  player.openSession(request);
  if (push && context.mounted) {
    context.push('/player');
  }
}

void openContentSession(BuildContext context, WidgetRef ref, ContentSession session) {
  final l = AppLocalizations.of(context);
  openRequest(context, request: buildContentRequest(ref, l, session));
}

void openVisualizationItem(BuildContext context, WidgetRef ref, VisualizationItem item) {
  final l = AppLocalizations.of(context);
  final repo = ref.read(repositoryProvider);
  final req = playbackFromVisualization(
    item,
    hindi: repo.language == 'hi',
    speed: repo.narrationSpeed,
    categoryLabel: l.catVisualization,
    typeLabel: visualizationTypeLabel(l, item.typeKey),
    voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
  );
  openRequest(context, request: req);
}

void openCustomSession(BuildContext context, WidgetRef ref, CustomSession session) {
  final l = AppLocalizations.of(context);
  final req = playbackFromCustomSession(session, categoryLabel: categoryLabel(l, 'custom'));
  openRequest(context, request: req);
}

/// Finds the PlaybackRequest for the last session id (built-in or custom).
PlaybackRequest? lastSessionRequest(LunaraRepository repo, AppLocalizations l) {
  final builtIn = ContentLibrary.sessionById(repo.lastSessionId);
  if (builtIn != null) {
    final hindi = repo.language == 'hi';
    return playbackFromContentSession(
      builtIn,
      hindi: hindi,
      speed: repo.narrationSpeed,
      categoryLabel: categoryLabel(l, builtIn.category),
      voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
    );
  }
  final custom = repo.customSessionById(repo.lastSessionId);
  if (custom != null) {
    return playbackFromCustomSession(custom, categoryLabel: categoryLabel(l, 'custom'));
  }
  final fallback = ContentLibrary.sessions.first;
  return playbackFromContentSession(
    fallback,
    hindi: repo.language == 'hi',
    speed: repo.narrationSpeed,
    categoryLabel: categoryLabel(l, fallback.category),
    voiceId: repo.selectedVoiceId.isEmpty ? null : repo.selectedVoiceId,
  );
}
