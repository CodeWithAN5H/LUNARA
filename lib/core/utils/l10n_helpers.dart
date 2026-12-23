import '../../l10n/generated/app_localizations.dart';

/// Small helpers that map content ids to localized labels.
String categoryLabel(AppLocalizations l, String id) {
  return switch (id) {
    'meditation' => l.catMeditation,
    'mindfulness' => l.catMindfulness,
    'breathing' => l.catBreathing,
    'stress' => l.catStressRelief,
    'relaxation' => l.catRelaxation,
    'sleep' => l.catSleep,
    'visualization' => l.catVisualization,
    'manifestation' => l.catManifestation,
    'affirmations' => l.catAffirmations,
    'gratitude' => l.catGratitude,
    'custom' => l.savedCustom,
    _ => l.catAll,
  };
}

String collectionLabel(AppLocalizations l, String key) {
  return switch (key) {
    'collectionInnerPeace' => l.collectionInnerPeace,
    'collectionManifestation' => l.collectionManifestation,
    'collectionSelfTrust' => l.collectionSelfTrust,
    'collectionGratitude' => l.collectionGratitude,
    'collectionCalm' => l.collectionCalm,
    'collectionSleep' => l.collectionSleep,
    'collectionPersonal' => l.collectionPersonal,
    _ => l.collectionPersonal,
  };
}

String visualizationTypeLabel(AppLocalizations l, String key) {
  return switch (key) {
    'typeFutureSelf' => l.typeFutureSelf,
    'typeGoal' => l.typeGoal,
    'typeDreamLife' => l.typeDreamLife,
    'typeGuidedImagery' => l.typeGuidedImagery,
    _ => l.typeCustom,
  };
}

String moodLabel(AppLocalizations l, String key) {
  return switch (key) {
    'moodHappy' => l.moodHappy,
    'moodCalm' => l.moodCalm,
    'moodAnxious' => l.moodAnxious,
    'moodLow' => l.moodLow,
    'moodStressed' => l.moodStressed,
    'moodTired' => l.moodTired,
    _ => key,
  };
}

/// Localized label for an ambience/music asset path.
String assetLabel(AppLocalizations l, String asset) {
  return switch (asset) {
    'assets/audio/rain.wav' => l.ambienceRain,
    'assets/audio/ocean.wav' => l.ambienceOcean,
    'assets/audio/forest.wav' => l.ambienceForest,
    'assets/audio/music_calm.wav' => l.musicCalm,
    'assets/audio/music_night.wav' => l.musicNight,
    'assets/audio/music_dawn.wav' => l.musicDawn,
    _ => l.ambienceNone,
  };
}
