// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'LUNARA';

  @override
  String get tagline => 'Slow down. Visualize. Arrive.';

  @override
  String get introPreparing => 'Preparing your quiet space…';

  @override
  String get introLoadingLibrary => 'Loading local library & preferences…';

  @override
  String get introCheckingVoices => 'Checking narration engines…';

  @override
  String get introWelcome => 'Welcome to LUNARA';

  @override
  String get introEnterNow => 'Enter now';

  @override
  String get skip => 'Skip';

  @override
  String get back => 'Back';

  @override
  String get continueAction => 'Continue';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get apply => 'Apply';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get add => 'Add';

  @override
  String get preview => 'Preview';

  @override
  String get import => 'Import';

  @override
  String get details => 'Details';

  @override
  String get info => 'Info';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get minUnit => 'min';

  @override
  String get secondsUnit => 's';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String greetingAfternoon(String name) {
    return 'Peaceful afternoon, $name';
  }

  @override
  String greetingEvening(String name) {
    return 'Quiet evening, $name';
  }

  @override
  String get greetingSubtitle => 'Take a slow breath. Your space is ready.';

  @override
  String get onboard1Eyebrow => '01 · Meditation';

  @override
  String get onboard1Title => 'A quiet world without pressure.';

  @override
  String get onboard1Desc =>
      'No streaks to guilt you, no noisy dashboards. Just gentle space to breathe, unwind, and sleep deeply.';

  @override
  String get onboard2Eyebrow => '02 · Visualization';

  @override
  String get onboard2Title => 'See your future clearly.';

  @override
  String get onboard2Desc =>
      'Guided future-self, goal, and dream-life imagery designed to feel grounded, calm, and personal.';

  @override
  String get onboard3Eyebrow => '03 · Manifestation & Script Studio';

  @override
  String get onboard3Title => 'Write your own inner voice.';

  @override
  String get onboard3Desc =>
      'Craft custom meditation & affirmation scripts with breathing pauses, ambient cues, and editable timelines.';

  @override
  String get onboard4Eyebrow => '04 · Personalize';

  @override
  String get onboard4Title => 'Set your gentle preferences.';

  @override
  String get onboard4Desc =>
      'Optional choices—you can adjust everything later in Profile.';

  @override
  String get preferredLanguage => 'Preferred Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी (Hindi)';

  @override
  String get whatBringsYou => 'What brings you here? (Optional)';

  @override
  String get goalSleep => 'Better Sleep';

  @override
  String get goalStress => 'Stress Relief';

  @override
  String get goalVisualization => 'Visualization';

  @override
  String get goalAffirmations => 'Daily Affirmations';

  @override
  String get enterLunara => 'Enter LUNARA';

  @override
  String get preferencesSaved => 'Preferences saved';

  @override
  String get navHome => 'Home';

  @override
  String get navExplore => 'Explore';

  @override
  String get navCreate => 'Create';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Profile';

  @override
  String get moodPrompt => 'How does your mind feel right now?';

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodCalm => 'Calm';

  @override
  String get moodAnxious => 'Anxious';

  @override
  String get moodLow => 'Low';

  @override
  String get moodStressed => 'Stressed';

  @override
  String get moodTired => 'Tired';

  @override
  String get moodCheckInDone => 'Check-in noted. Tailoring calm suggestions.';

  @override
  String get recommendedForTonight => 'Recommended for tonight';

  @override
  String get beginSession => 'Begin session';

  @override
  String get quickBreath => 'Quick breath';

  @override
  String get continueListening => 'Continue listening';

  @override
  String get resume => 'Resume';

  @override
  String get dailyAffirmation => 'Daily affirmation';

  @override
  String get allAffirmations => 'All affirmations';

  @override
  String get gratitudeNotesLink => 'Gratitude & Notes →';

  @override
  String get visualizationsTitle => 'Visualizations';

  @override
  String get openSpace => 'Open space';

  @override
  String get recentlyPlayed => 'Recently played';

  @override
  String get yourRhythm => 'Your Rhythm';

  @override
  String rhythmSummary(int minutes, int sessions, int days) {
    return '$minutes mindful min · $sessions sessions · $days quiet days';
  }

  @override
  String percentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String get exploreTitle => 'Explore';

  @override
  String get searchHint => 'Search sleep, forest, breathing, gratitude…';

  @override
  String get badgeGuided => 'Guided';

  @override
  String get badgeDaily => 'Daily';

  @override
  String get featuredVisualization => 'Visualization';

  @override
  String get featuredVisualizationSub => 'Future-self & goals';

  @override
  String get featuredAffirmations => 'Affirmations';

  @override
  String get featuredAffirmationsSub => 'Curated & gratitude';

  @override
  String get catAll => 'All';

  @override
  String get catMeditation => 'Meditation';

  @override
  String get catMindfulness => 'Mindfulness';

  @override
  String get catBreathing => 'Breathing';

  @override
  String get catStressRelief => 'Stress Relief';

  @override
  String get catRelaxation => 'Relaxation';

  @override
  String get catSleep => 'Sleep';

  @override
  String get catVisualization => 'Visualization';

  @override
  String get catManifestation => 'Manifestation';

  @override
  String get catAffirmations => 'Affirmations';

  @override
  String get catGratitude => 'Gratitude';

  @override
  String noResults(String query) {
    return 'No sessions match \"$query\".';
  }

  @override
  String get resetFilters => 'Reset filters';

  @override
  String get categoryEmpty => 'No sessions in this category yet.';

  @override
  String get visualizationTitle => 'Visualization';

  @override
  String get guidedSpaces => 'Guided Spaces';

  @override
  String beginVisualization(int min) {
    return 'Begin $min min visualization';
  }

  @override
  String get typeFutureSelf => 'Future-Self Visualization';

  @override
  String get typeGoal => 'Goal Visualization';

  @override
  String get typeDreamLife => 'Dream-Life Visualization';

  @override
  String get typeGuidedImagery => 'Guided Imagery';

  @override
  String get typeCustom => 'Custom Visualization';

  @override
  String get customVisualization => 'Create a custom visualization';

  @override
  String get customVisualizationHint =>
      'Describe the scene you want to visualize…';

  @override
  String get customVisualizationTitle => 'My quiet place';

  @override
  String get customSessionTitle => 'Custom visualization';

  @override
  String get affirmationsTitle => 'Affirmations';

  @override
  String get addPersonalAffirmation => 'Add a personal affirmation';

  @override
  String get affirmationHint => 'Write something true and gentle…';

  @override
  String get addAffirmationDone => 'Personal affirmation added';

  @override
  String get gratitudePractice => 'Gratitude Practice';

  @override
  String get gratitudeHint => 'One quiet thing I\'m grateful for…';

  @override
  String get gratitudeDone => 'Gratitude note saved';

  @override
  String get collectionInnerPeace => 'Inner Peace';

  @override
  String get collectionManifestation => 'Manifestation';

  @override
  String get collectionSelfTrust => 'Self-Trust';

  @override
  String get collectionGratitude => 'Gratitude';

  @override
  String get collectionCalm => 'Calm';

  @override
  String get collectionSleep => 'Sleep';

  @override
  String get collectionPersonal => 'Personal';

  @override
  String get signatureFeature => 'Signature Feature';

  @override
  String get scriptStudio => 'Script Studio';

  @override
  String get sessionTitle => 'Session Title';

  @override
  String get sessionDescription => 'Description';

  @override
  String get scriptLabel => 'Meditation Script & Cues';

  @override
  String get deviceNarration => 'Device Narration';

  @override
  String get buildTimeline => 'Build Timeline';

  @override
  String get saveSession => 'Save Session';

  @override
  String get editableTimeline => 'Editable Playback Timeline';

  @override
  String get tapEditSegment => 'Tap Edit on any segment';

  @override
  String timelineBuilt(int count) {
    return 'Timeline built ($count segments)';
  }

  @override
  String segmentN(int n, String value) {
    return 'Segment $n · Est. $value';
  }

  @override
  String get editSegment => 'Edit Timeline Segment';

  @override
  String get narrationLine => 'Narration Line';

  @override
  String get durationValue => 'Duration / Cue Value';

  @override
  String get durationHint => 'e.g. 10s, rain, slow';

  @override
  String get segmentUpdated => 'Segment updated';

  @override
  String get savedCustomSession => 'Saved custom session to Saved';

  @override
  String get scriptImported => 'Script imported into Studio';

  @override
  String get importFailedTitle => 'Could not read that document';

  @override
  String importFailedBody(String name, String error) {
    return '\"$name\" was kept unchanged. Only plain text could be extracted: $error';
  }

  @override
  String get chooseFile => 'Choose a document (TXT, MD, PDF, DOCX)';

  @override
  String importedMeta(int count, String file) {
    return '$count segments · $file';
  }

  @override
  String get newSessionDefault => 'Midnight Rain Sanctuary';

  @override
  String get untitledScript => 'Untitled Midnight Script';

  @override
  String get emptyScript => 'Write or import a script to build a timeline.';

  @override
  String get customSettings => 'Session settings';

  @override
  String get voiceLabel => 'Voice';

  @override
  String get speedLabel => 'Narration speed';

  @override
  String get ambienceLabel => 'Ambience';

  @override
  String get musicLabel => 'Background music';

  @override
  String get durationLabel => 'Duration';

  @override
  String get ambienceNone => 'None';

  @override
  String get musicNone => 'None';

  @override
  String get ambienceRain => 'Rain';

  @override
  String get ambienceOcean => 'Ocean';

  @override
  String get ambienceForest => 'Forest';

  @override
  String get musicCalm => 'Calm pad';

  @override
  String get musicNight => 'Night pad';

  @override
  String get musicDawn => 'Dawn pad';

  @override
  String get customSessionSaved => 'Custom session saved';

  @override
  String get addCue => 'Quick cues';

  @override
  String get importOriginalPreserved =>
      'Original file is preserved in local storage.';

  @override
  String get playerBadge => 'Now Playing';

  @override
  String get quietModeOn => 'Quiet interface enabled';

  @override
  String get quietModeOff => 'Full controls visible';

  @override
  String get sessionComplete => 'Session complete. Take your time.';

  @override
  String get savedToLibrary => 'Saved to your library';

  @override
  String get removedFromSaved => 'Removed from Saved';

  @override
  String get voiceLayer => 'Voice';

  @override
  String get ambienceLayer => 'Ambience';

  @override
  String get musicLayer => 'Music';

  @override
  String get pauseLabel => 'Pause';

  @override
  String get playLabel => 'Play';

  @override
  String get leaveSessionTitle => 'Leave this session?';

  @override
  String get leaveSessionBody =>
      'Your quiet moment is still in progress. You can minimize it or exit gently.';

  @override
  String get keepListening => 'Keep listening';

  @override
  String get exitSessionLabel => 'Exit session';

  @override
  String get minimizePlayer => 'Minimize player';

  @override
  String get toggleQuiet => 'Toggle quiet interface';

  @override
  String get narrationUnavailable =>
      'Narration is not available on this device. The session continues with ambience only.';

  @override
  String get rewind15 => '-15s';

  @override
  String get forward15 => '+15s';

  @override
  String get sessionPreview => 'Session preview';

  @override
  String get completedBadge => 'Completed';

  @override
  String get voiceLibrary => 'Voice Library';

  @override
  String get voiceLibraryIntro =>
      'LUNARA uses the text-to-speech engines installed on your device. Additional free neural voice packs can be added later; packs are only marked offline when they are really installed.';

  @override
  String get allLanguages => 'All Languages';

  @override
  String get englishLang => 'English';

  @override
  String get hindiLang => 'Hindi (हिन्दी)';

  @override
  String get voiceOfflineReady => 'Offline Ready';

  @override
  String get voiceOnline => 'Needs network';

  @override
  String get useVoice => 'Use Voice';

  @override
  String get activeVoice => 'Active Voice';

  @override
  String get voiceUpdated => 'Narrator voice updated';

  @override
  String get voicePreview => 'Preview';

  @override
  String get noVoicesFound => 'No voices found for this filter.';

  @override
  String get ttsUnavailableTitle => 'No narration engine found';

  @override
  String get ttsUnavailableBody =>
      'Install or enable a text-to-speech engine in Android Settings, then download the English or Hindi voice data for offline use.';

  @override
  String get openTtsSettings => 'Open Android TTS settings';

  @override
  String get deviceVoices => 'Device voices';

  @override
  String get voicePacksTitle => 'Additional voice packs';

  @override
  String get voicePacksBody =>
      'Free neural engines (Kokoro, Piper, Sherpa-ONNX, RHVoice) are not bundled in V1. The provider interface is ready for them, and none are shown as installed.';

  @override
  String get voicePreviewStarted => 'Playing voice preview';

  @override
  String get voiceEngineLabel => 'Engine';

  @override
  String get voiceQualityLabel => 'Quality';

  @override
  String get voiceLatencyLabel => 'Speed';

  @override
  String get defaultVoiceName => 'System default';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedMeditations => 'Meditations';

  @override
  String get savedAffirmations => 'Affirmations';

  @override
  String get savedCustom => 'Custom Sessions';

  @override
  String get savedScripts => 'Imported Scripts';

  @override
  String get savedDownloads => 'Downloaded';

  @override
  String get emptySavedMeditations => 'No saved meditations yet.';

  @override
  String get emptySavedAffirmations => 'No favourite affirmations yet.';

  @override
  String get emptySavedCustom =>
      'Create a custom session in Script Studio to see it here.';

  @override
  String get emptySavedScripts =>
      'No imported scripts yet. Use Script Studio to import.';

  @override
  String get emptyDownloads =>
      'No voice packs downloaded. Device voices are managed in Android settings.';

  @override
  String get profileTitle => 'Profile & Settings';

  @override
  String get localProfile => 'Personal Sanctuary · Local Profile';

  @override
  String get languageLabel => 'Language';

  @override
  String get switchLang => 'Switch EN / HI';

  @override
  String get languageChangedHi => 'भाषा हिन्दी में बदली गई';

  @override
  String get languageChangedEn => 'Language set to English';

  @override
  String get voiceLibraryNarration => 'Voice Library & Narration';

  @override
  String get appearance => 'Appearance';

  @override
  String get appearanceSubtitle => 'Midnight Dreamscape / Soft Dusk';

  @override
  String get toggleLabel => 'Toggle';

  @override
  String get duskActive => 'Soft Dusk palette active';

  @override
  String get midnightActive => 'Midnight Dreamscape active';

  @override
  String get gentleReminders => 'Gentle Reminders';

  @override
  String get remindersSubtitle => 'Quiet evening check-in at 9:30 PM';

  @override
  String get remindersOn => 'Gentle evening reminder enabled';

  @override
  String get remindersOff => 'Reminders paused';

  @override
  String get privacyLocalData => 'Privacy & Local Data';

  @override
  String get privacySubtitle => 'Scripts and journals stay on your device';

  @override
  String get privacyDialogTitle => 'Privacy & Local Sanctuary';

  @override
  String get privacyDialogBody =>
      'LUNARA keeps your custom scripts, affirmations, mood check-ins, and listening history on this device only. There is no account, no advertising, no subscription, and no cloud server. Internet is used only if you choose to download a voice pack.';

  @override
  String get understood => 'Understood';

  @override
  String get minutesStat => 'Minutes';

  @override
  String get sessionsStat => 'Sessions';

  @override
  String get quietDaysStat => 'Quiet Days';

  @override
  String get nameLabel => 'Your name';

  @override
  String get historyTitle => 'Listening history';

  @override
  String get historyEmpty => 'No sessions completed yet.';

  @override
  String get audioSettings => 'Audio settings';

  @override
  String get narrationSettings => 'Narration settings';

  @override
  String get voiceVolume => 'Voice volume';

  @override
  String get ambienceVolume => 'Ambience volume';

  @override
  String get musicVolume => 'Music volume';

  @override
  String get narrationSpeed => 'Narration speed';

  @override
  String get pitchLabel => 'Pitch';

  @override
  String get dailyGoalTitle => 'Personal goal';

  @override
  String get dailyGoalLabel => 'Daily goal (minutes, optional)';

  @override
  String get reminderTimeLabel => 'Reminder time';

  @override
  String get notificationsPermissionDenied =>
      'Notification permission is off. Enable it in Android settings to receive reminders.';

  @override
  String get aboutTitle => 'About';

  @override
  String aboutBody(String version) {
    return 'LUNARA is free, with no ads, no subscriptions, and no login. Version $version.';
  }

  @override
  String get progressTitle => 'Progress';

  @override
  String minutesCompleted(int n) {
    return '$n min';
  }

  @override
  String get deleteEntry => 'Delete';

  @override
  String get clearHistory => 'Clear history';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get quickBreathTitle => '4 · 4 · 6 Calm Breath';

  @override
  String get quickBreathBody =>
      'Inhale for 4 seconds, hold gently for 4, and exhale slowly for 6.';

  @override
  String get breathe => 'Breathe';

  @override
  String get breathingTitle => 'Breathing';

  @override
  String get inhale => 'Inhale';

  @override
  String get hold => 'Hold';

  @override
  String get exhale => 'Exhale';

  @override
  String get inhaleSeconds => 'Inhale (seconds)';

  @override
  String get holdSeconds => 'Hold (seconds)';

  @override
  String get exhaleSeconds => 'Exhale (seconds)';

  @override
  String get cyclesLabel => 'Cycles';

  @override
  String get startBreathing => 'Start';

  @override
  String get stopBreathing => 'Stop';

  @override
  String get breathingComplete => 'Breathing practice complete.';

  @override
  String get withNarration => 'Voice cues';

  @override
  String get withAmbience => 'Ambience';

  @override
  String get silentTimerTitle => 'Silent Meditation Timer';

  @override
  String get silentTimerDesc => 'A quiet timer for unguided sitting.';

  @override
  String get startTimer => 'Start timer';

  @override
  String get pauseTimer => 'Pause';

  @override
  String get resumeTimer => 'Resume';

  @override
  String get resetTimer => 'Reset';

  @override
  String get timerDone => 'Timer complete. Take your time.';

  @override
  String get quickCalmLabel => 'Quick calm · 2 min breath';

  @override
  String get breathingDurationLabel => 'Duration (minutes)';

  @override
  String get startBreathingSession => 'Start breathing';

  @override
  String get secondsShort => 'sec';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get audioError => 'Could not start audio playback.';

  @override
  String get noAmbience => 'No ambience';

  @override
  String get noMusic => 'No music';

  @override
  String get voiceSample =>
      'Take a slow breath in, and let your shoulders soften.';

  @override
  String get packNotIncluded => 'Not included in V1';

  @override
  String get openInStudio => 'Open in Studio';

  @override
  String get deleteSegment => 'Delete segment';

  @override
  String get customVisualizationSaved => 'Custom visualization saved';

  @override
  String get visualizationPromptLabel => 'What would you like to visualize?';

  @override
  String get timerLengthLabel => 'Timer length (minutes)';

  @override
  String get nameUpdated => 'Name updated';

  @override
  String get editName => 'Edit name';

  @override
  String get goalNone => 'No goal';

  @override
  String get voiceDefaultOption => 'System default';

  @override
  String get reminderTimeUpdated => 'Reminder time updated';

  @override
  String get breathingStopped => 'Breathing practice stopped';

  @override
  String get reminderNotificationBody =>
      'Take a slow breath. Your quiet space is ready.';
}
