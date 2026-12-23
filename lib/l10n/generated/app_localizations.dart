import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'LUNARA'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Slow down. Visualize. Arrive.'**
  String get tagline;

  /// No description provided for @introPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your quiet space…'**
  String get introPreparing;

  /// No description provided for @introLoadingLibrary.
  ///
  /// In en, this message translates to:
  /// **'Loading local library & preferences…'**
  String get introLoadingLibrary;

  /// No description provided for @introCheckingVoices.
  ///
  /// In en, this message translates to:
  /// **'Checking narration engines…'**
  String get introCheckingVoices;

  /// No description provided for @introWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to LUNARA'**
  String get introWelcome;

  /// No description provided for @introEnterNow.
  ///
  /// In en, this message translates to:
  /// **'Enter now'**
  String get introEnterNow;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @info.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get info;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @minUnit.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minUnit;

  /// No description provided for @secondsUnit.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get secondsUnit;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Peaceful afternoon, {name}'**
  String greetingAfternoon(String name);

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Quiet evening, {name}'**
  String greetingEvening(String name);

  /// No description provided for @greetingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a slow breath. Your space is ready.'**
  String get greetingSubtitle;

  /// No description provided for @onboard1Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'01 · Meditation'**
  String get onboard1Eyebrow;

  /// No description provided for @onboard1Title.
  ///
  /// In en, this message translates to:
  /// **'A quiet world without pressure.'**
  String get onboard1Title;

  /// No description provided for @onboard1Desc.
  ///
  /// In en, this message translates to:
  /// **'No streaks to guilt you, no noisy dashboards. Just gentle space to breathe, unwind, and sleep deeply.'**
  String get onboard1Desc;

  /// No description provided for @onboard2Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'02 · Visualization'**
  String get onboard2Eyebrow;

  /// No description provided for @onboard2Title.
  ///
  /// In en, this message translates to:
  /// **'See your future clearly.'**
  String get onboard2Title;

  /// No description provided for @onboard2Desc.
  ///
  /// In en, this message translates to:
  /// **'Guided future-self, goal, and dream-life imagery designed to feel grounded, calm, and personal.'**
  String get onboard2Desc;

  /// No description provided for @onboard3Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'03 · Manifestation & Script Studio'**
  String get onboard3Eyebrow;

  /// No description provided for @onboard3Title.
  ///
  /// In en, this message translates to:
  /// **'Write your own inner voice.'**
  String get onboard3Title;

  /// No description provided for @onboard3Desc.
  ///
  /// In en, this message translates to:
  /// **'Craft custom meditation & affirmation scripts with breathing pauses, ambient cues, and editable timelines.'**
  String get onboard3Desc;

  /// No description provided for @onboard4Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'04 · Personalize'**
  String get onboard4Eyebrow;

  /// No description provided for @onboard4Title.
  ///
  /// In en, this message translates to:
  /// **'Set your gentle preferences.'**
  String get onboard4Title;

  /// No description provided for @onboard4Desc.
  ///
  /// In en, this message translates to:
  /// **'Optional choices—you can adjust everything later in Profile.'**
  String get onboard4Desc;

  /// No description provided for @preferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Preferred Language'**
  String get preferredLanguage;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी (Hindi)'**
  String get languageHindi;

  /// No description provided for @whatBringsYou.
  ///
  /// In en, this message translates to:
  /// **'What brings you here? (Optional)'**
  String get whatBringsYou;

  /// No description provided for @goalSleep.
  ///
  /// In en, this message translates to:
  /// **'Better Sleep'**
  String get goalSleep;

  /// No description provided for @goalStress.
  ///
  /// In en, this message translates to:
  /// **'Stress Relief'**
  String get goalStress;

  /// No description provided for @goalVisualization.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get goalVisualization;

  /// No description provided for @goalAffirmations.
  ///
  /// In en, this message translates to:
  /// **'Daily Affirmations'**
  String get goalAffirmations;

  /// No description provided for @enterLunara.
  ///
  /// In en, this message translates to:
  /// **'Enter LUNARA'**
  String get enterLunara;

  /// No description provided for @preferencesSaved.
  ///
  /// In en, this message translates to:
  /// **'Preferences saved'**
  String get preferencesSaved;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get navExplore;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @moodPrompt.
  ///
  /// In en, this message translates to:
  /// **'How does your mind feel right now?'**
  String get moodPrompt;

  /// No description provided for @moodHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get moodHappy;

  /// No description provided for @moodCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get moodCalm;

  /// No description provided for @moodAnxious.
  ///
  /// In en, this message translates to:
  /// **'Anxious'**
  String get moodAnxious;

  /// No description provided for @moodLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get moodLow;

  /// No description provided for @moodStressed.
  ///
  /// In en, this message translates to:
  /// **'Stressed'**
  String get moodStressed;

  /// No description provided for @moodTired.
  ///
  /// In en, this message translates to:
  /// **'Tired'**
  String get moodTired;

  /// No description provided for @moodCheckInDone.
  ///
  /// In en, this message translates to:
  /// **'Check-in noted. Tailoring calm suggestions.'**
  String get moodCheckInDone;

  /// No description provided for @recommendedForTonight.
  ///
  /// In en, this message translates to:
  /// **'Recommended for tonight'**
  String get recommendedForTonight;

  /// No description provided for @beginSession.
  ///
  /// In en, this message translates to:
  /// **'Begin session'**
  String get beginSession;

  /// No description provided for @quickBreath.
  ///
  /// In en, this message translates to:
  /// **'Quick breath'**
  String get quickBreath;

  /// No description provided for @continueListening.
  ///
  /// In en, this message translates to:
  /// **'Continue listening'**
  String get continueListening;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @dailyAffirmation.
  ///
  /// In en, this message translates to:
  /// **'Daily affirmation'**
  String get dailyAffirmation;

  /// No description provided for @allAffirmations.
  ///
  /// In en, this message translates to:
  /// **'All affirmations'**
  String get allAffirmations;

  /// No description provided for @gratitudeNotesLink.
  ///
  /// In en, this message translates to:
  /// **'Gratitude & Notes →'**
  String get gratitudeNotesLink;

  /// No description provided for @visualizationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Visualizations'**
  String get visualizationsTitle;

  /// No description provided for @openSpace.
  ///
  /// In en, this message translates to:
  /// **'Open space'**
  String get openSpace;

  /// No description provided for @recentlyPlayed.
  ///
  /// In en, this message translates to:
  /// **'Recently played'**
  String get recentlyPlayed;

  /// No description provided for @yourRhythm.
  ///
  /// In en, this message translates to:
  /// **'Your Rhythm'**
  String get yourRhythm;

  /// No description provided for @rhythmSummary.
  ///
  /// In en, this message translates to:
  /// **'{minutes} mindful min · {sessions} sessions · {days} quiet days'**
  String rhythmSummary(int minutes, int sessions, int days);

  /// No description provided for @percentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String percentComplete(int percent);

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search sleep, forest, breathing, gratitude…'**
  String get searchHint;

  /// No description provided for @badgeGuided.
  ///
  /// In en, this message translates to:
  /// **'Guided'**
  String get badgeGuided;

  /// No description provided for @badgeDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get badgeDaily;

  /// No description provided for @featuredVisualization.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get featuredVisualization;

  /// No description provided for @featuredVisualizationSub.
  ///
  /// In en, this message translates to:
  /// **'Future-self & goals'**
  String get featuredVisualizationSub;

  /// No description provided for @featuredAffirmations.
  ///
  /// In en, this message translates to:
  /// **'Affirmations'**
  String get featuredAffirmations;

  /// No description provided for @featuredAffirmationsSub.
  ///
  /// In en, this message translates to:
  /// **'Curated & gratitude'**
  String get featuredAffirmationsSub;

  /// No description provided for @catAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get catAll;

  /// No description provided for @catMeditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get catMeditation;

  /// No description provided for @catMindfulness.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get catMindfulness;

  /// No description provided for @catBreathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get catBreathing;

  /// No description provided for @catStressRelief.
  ///
  /// In en, this message translates to:
  /// **'Stress Relief'**
  String get catStressRelief;

  /// No description provided for @catRelaxation.
  ///
  /// In en, this message translates to:
  /// **'Relaxation'**
  String get catRelaxation;

  /// No description provided for @catSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get catSleep;

  /// No description provided for @catVisualization.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get catVisualization;

  /// No description provided for @catManifestation.
  ///
  /// In en, this message translates to:
  /// **'Manifestation'**
  String get catManifestation;

  /// No description provided for @catAffirmations.
  ///
  /// In en, this message translates to:
  /// **'Affirmations'**
  String get catAffirmations;

  /// No description provided for @catGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get catGratitude;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No sessions match \"{query}\".'**
  String noResults(String query);

  /// No description provided for @resetFilters.
  ///
  /// In en, this message translates to:
  /// **'Reset filters'**
  String get resetFilters;

  /// No description provided for @categoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions in this category yet.'**
  String get categoryEmpty;

  /// No description provided for @visualizationTitle.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get visualizationTitle;

  /// No description provided for @guidedSpaces.
  ///
  /// In en, this message translates to:
  /// **'Guided Spaces'**
  String get guidedSpaces;

  /// No description provided for @beginVisualization.
  ///
  /// In en, this message translates to:
  /// **'Begin {min} min visualization'**
  String beginVisualization(int min);

  /// No description provided for @typeFutureSelf.
  ///
  /// In en, this message translates to:
  /// **'Future-Self Visualization'**
  String get typeFutureSelf;

  /// No description provided for @typeGoal.
  ///
  /// In en, this message translates to:
  /// **'Goal Visualization'**
  String get typeGoal;

  /// No description provided for @typeDreamLife.
  ///
  /// In en, this message translates to:
  /// **'Dream-Life Visualization'**
  String get typeDreamLife;

  /// No description provided for @typeGuidedImagery.
  ///
  /// In en, this message translates to:
  /// **'Guided Imagery'**
  String get typeGuidedImagery;

  /// No description provided for @typeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Visualization'**
  String get typeCustom;

  /// No description provided for @customVisualization.
  ///
  /// In en, this message translates to:
  /// **'Create a custom visualization'**
  String get customVisualization;

  /// No description provided for @customVisualizationHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the scene you want to visualize…'**
  String get customVisualizationHint;

  /// No description provided for @customVisualizationTitle.
  ///
  /// In en, this message translates to:
  /// **'My quiet place'**
  String get customVisualizationTitle;

  /// No description provided for @customSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom visualization'**
  String get customSessionTitle;

  /// No description provided for @affirmationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Affirmations'**
  String get affirmationsTitle;

  /// No description provided for @addPersonalAffirmation.
  ///
  /// In en, this message translates to:
  /// **'Add a personal affirmation'**
  String get addPersonalAffirmation;

  /// No description provided for @affirmationHint.
  ///
  /// In en, this message translates to:
  /// **'Write something true and gentle…'**
  String get affirmationHint;

  /// No description provided for @addAffirmationDone.
  ///
  /// In en, this message translates to:
  /// **'Personal affirmation added'**
  String get addAffirmationDone;

  /// No description provided for @gratitudePractice.
  ///
  /// In en, this message translates to:
  /// **'Gratitude Practice'**
  String get gratitudePractice;

  /// No description provided for @gratitudeHint.
  ///
  /// In en, this message translates to:
  /// **'One quiet thing I\'m grateful for…'**
  String get gratitudeHint;

  /// No description provided for @gratitudeDone.
  ///
  /// In en, this message translates to:
  /// **'Gratitude note saved'**
  String get gratitudeDone;

  /// No description provided for @collectionInnerPeace.
  ///
  /// In en, this message translates to:
  /// **'Inner Peace'**
  String get collectionInnerPeace;

  /// No description provided for @collectionManifestation.
  ///
  /// In en, this message translates to:
  /// **'Manifestation'**
  String get collectionManifestation;

  /// No description provided for @collectionSelfTrust.
  ///
  /// In en, this message translates to:
  /// **'Self-Trust'**
  String get collectionSelfTrust;

  /// No description provided for @collectionGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get collectionGratitude;

  /// No description provided for @collectionCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm'**
  String get collectionCalm;

  /// No description provided for @collectionSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get collectionSleep;

  /// No description provided for @collectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get collectionPersonal;

  /// No description provided for @signatureFeature.
  ///
  /// In en, this message translates to:
  /// **'Signature Feature'**
  String get signatureFeature;

  /// No description provided for @scriptStudio.
  ///
  /// In en, this message translates to:
  /// **'Script Studio'**
  String get scriptStudio;

  /// No description provided for @sessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Session Title'**
  String get sessionTitle;

  /// No description provided for @sessionDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get sessionDescription;

  /// No description provided for @scriptLabel.
  ///
  /// In en, this message translates to:
  /// **'Meditation Script & Cues'**
  String get scriptLabel;

  /// No description provided for @deviceNarration.
  ///
  /// In en, this message translates to:
  /// **'Device Narration'**
  String get deviceNarration;

  /// No description provided for @buildTimeline.
  ///
  /// In en, this message translates to:
  /// **'Build Timeline'**
  String get buildTimeline;

  /// No description provided for @saveSession.
  ///
  /// In en, this message translates to:
  /// **'Save Session'**
  String get saveSession;

  /// No description provided for @editableTimeline.
  ///
  /// In en, this message translates to:
  /// **'Editable Playback Timeline'**
  String get editableTimeline;

  /// No description provided for @tapEditSegment.
  ///
  /// In en, this message translates to:
  /// **'Tap Edit on any segment'**
  String get tapEditSegment;

  /// No description provided for @timelineBuilt.
  ///
  /// In en, this message translates to:
  /// **'Timeline built ({count} segments)'**
  String timelineBuilt(int count);

  /// No description provided for @segmentN.
  ///
  /// In en, this message translates to:
  /// **'Segment {n} · Est. {value}'**
  String segmentN(int n, String value);

  /// No description provided for @editSegment.
  ///
  /// In en, this message translates to:
  /// **'Edit Timeline Segment'**
  String get editSegment;

  /// No description provided for @narrationLine.
  ///
  /// In en, this message translates to:
  /// **'Narration Line'**
  String get narrationLine;

  /// No description provided for @durationValue.
  ///
  /// In en, this message translates to:
  /// **'Duration / Cue Value'**
  String get durationValue;

  /// No description provided for @durationHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 10s, rain, slow'**
  String get durationHint;

  /// No description provided for @segmentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Segment updated'**
  String get segmentUpdated;

  /// No description provided for @savedCustomSession.
  ///
  /// In en, this message translates to:
  /// **'Saved custom session to Saved'**
  String get savedCustomSession;

  /// No description provided for @scriptImported.
  ///
  /// In en, this message translates to:
  /// **'Script imported into Studio'**
  String get scriptImported;

  /// No description provided for @importFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not read that document'**
  String get importFailedTitle;

  /// No description provided for @importFailedBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" was kept unchanged. Only plain text could be extracted: {error}'**
  String importFailedBody(String name, String error);

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a document (TXT, MD, PDF, DOCX)'**
  String get chooseFile;

  /// No description provided for @importedMeta.
  ///
  /// In en, this message translates to:
  /// **'{count} segments · {file}'**
  String importedMeta(int count, String file);

  /// No description provided for @newSessionDefault.
  ///
  /// In en, this message translates to:
  /// **'Midnight Rain Sanctuary'**
  String get newSessionDefault;

  /// No description provided for @untitledScript.
  ///
  /// In en, this message translates to:
  /// **'Untitled Midnight Script'**
  String get untitledScript;

  /// No description provided for @emptyScript.
  ///
  /// In en, this message translates to:
  /// **'Write or import a script to build a timeline.'**
  String get emptyScript;

  /// No description provided for @customSettings.
  ///
  /// In en, this message translates to:
  /// **'Session settings'**
  String get customSettings;

  /// No description provided for @voiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceLabel;

  /// No description provided for @speedLabel.
  ///
  /// In en, this message translates to:
  /// **'Narration speed'**
  String get speedLabel;

  /// No description provided for @ambienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get ambienceLabel;

  /// No description provided for @musicLabel.
  ///
  /// In en, this message translates to:
  /// **'Background music'**
  String get musicLabel;

  /// No description provided for @durationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get durationLabel;

  /// No description provided for @ambienceNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get ambienceNone;

  /// No description provided for @musicNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get musicNone;

  /// No description provided for @ambienceRain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get ambienceRain;

  /// No description provided for @ambienceOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get ambienceOcean;

  /// No description provided for @ambienceForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get ambienceForest;

  /// No description provided for @musicCalm.
  ///
  /// In en, this message translates to:
  /// **'Calm pad'**
  String get musicCalm;

  /// No description provided for @musicNight.
  ///
  /// In en, this message translates to:
  /// **'Night pad'**
  String get musicNight;

  /// No description provided for @musicDawn.
  ///
  /// In en, this message translates to:
  /// **'Dawn pad'**
  String get musicDawn;

  /// No description provided for @customSessionSaved.
  ///
  /// In en, this message translates to:
  /// **'Custom session saved'**
  String get customSessionSaved;

  /// No description provided for @addCue.
  ///
  /// In en, this message translates to:
  /// **'Quick cues'**
  String get addCue;

  /// No description provided for @importOriginalPreserved.
  ///
  /// In en, this message translates to:
  /// **'Original file is preserved in local storage.'**
  String get importOriginalPreserved;

  /// No description provided for @playerBadge.
  ///
  /// In en, this message translates to:
  /// **'Now Playing'**
  String get playerBadge;

  /// No description provided for @quietModeOn.
  ///
  /// In en, this message translates to:
  /// **'Quiet interface enabled'**
  String get quietModeOn;

  /// No description provided for @quietModeOff.
  ///
  /// In en, this message translates to:
  /// **'Full controls visible'**
  String get quietModeOff;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Session complete. Take your time.'**
  String get sessionComplete;

  /// No description provided for @savedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to your library'**
  String get savedToLibrary;

  /// No description provided for @removedFromSaved.
  ///
  /// In en, this message translates to:
  /// **'Removed from Saved'**
  String get removedFromSaved;

  /// No description provided for @voiceLayer.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voiceLayer;

  /// No description provided for @ambienceLayer.
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get ambienceLayer;

  /// No description provided for @musicLayer.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicLayer;

  /// No description provided for @pauseLabel.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseLabel;

  /// No description provided for @playLabel.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playLabel;

  /// No description provided for @leaveSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave this session?'**
  String get leaveSessionTitle;

  /// No description provided for @leaveSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Your quiet moment is still in progress. You can minimize it or exit gently.'**
  String get leaveSessionBody;

  /// No description provided for @keepListening.
  ///
  /// In en, this message translates to:
  /// **'Keep listening'**
  String get keepListening;

  /// No description provided for @exitSessionLabel.
  ///
  /// In en, this message translates to:
  /// **'Exit session'**
  String get exitSessionLabel;

  /// No description provided for @minimizePlayer.
  ///
  /// In en, this message translates to:
  /// **'Minimize player'**
  String get minimizePlayer;

  /// No description provided for @toggleQuiet.
  ///
  /// In en, this message translates to:
  /// **'Toggle quiet interface'**
  String get toggleQuiet;

  /// No description provided for @narrationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Narration is not available on this device. The session continues with ambience only.'**
  String get narrationUnavailable;

  /// No description provided for @rewind15.
  ///
  /// In en, this message translates to:
  /// **'-15s'**
  String get rewind15;

  /// No description provided for @forward15.
  ///
  /// In en, this message translates to:
  /// **'+15s'**
  String get forward15;

  /// No description provided for @sessionPreview.
  ///
  /// In en, this message translates to:
  /// **'Session preview'**
  String get sessionPreview;

  /// No description provided for @completedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedBadge;

  /// No description provided for @voiceLibrary.
  ///
  /// In en, this message translates to:
  /// **'Voice Library'**
  String get voiceLibrary;

  /// No description provided for @voiceLibraryIntro.
  ///
  /// In en, this message translates to:
  /// **'LUNARA uses the text-to-speech engines installed on your device. Additional free neural voice packs can be added later; packs are only marked offline when they are really installed.'**
  String get voiceLibraryIntro;

  /// No description provided for @allLanguages.
  ///
  /// In en, this message translates to:
  /// **'All Languages'**
  String get allLanguages;

  /// No description provided for @englishLang.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishLang;

  /// No description provided for @hindiLang.
  ///
  /// In en, this message translates to:
  /// **'Hindi (हिन्दी)'**
  String get hindiLang;

  /// No description provided for @voiceOfflineReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Ready'**
  String get voiceOfflineReady;

  /// No description provided for @voiceOnline.
  ///
  /// In en, this message translates to:
  /// **'Needs network'**
  String get voiceOnline;

  /// No description provided for @useVoice.
  ///
  /// In en, this message translates to:
  /// **'Use Voice'**
  String get useVoice;

  /// No description provided for @activeVoice.
  ///
  /// In en, this message translates to:
  /// **'Active Voice'**
  String get activeVoice;

  /// No description provided for @voiceUpdated.
  ///
  /// In en, this message translates to:
  /// **'Narrator voice updated'**
  String get voiceUpdated;

  /// No description provided for @voicePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get voicePreview;

  /// No description provided for @noVoicesFound.
  ///
  /// In en, this message translates to:
  /// **'No voices found for this filter.'**
  String get noVoicesFound;

  /// No description provided for @ttsUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'No narration engine found'**
  String get ttsUnavailableTitle;

  /// No description provided for @ttsUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Install or enable a text-to-speech engine in Android Settings, then download the English or Hindi voice data for offline use.'**
  String get ttsUnavailableBody;

  /// No description provided for @openTtsSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Android TTS settings'**
  String get openTtsSettings;

  /// No description provided for @deviceVoices.
  ///
  /// In en, this message translates to:
  /// **'Device voices'**
  String get deviceVoices;

  /// No description provided for @voicePacksTitle.
  ///
  /// In en, this message translates to:
  /// **'Additional voice packs'**
  String get voicePacksTitle;

  /// No description provided for @voicePacksBody.
  ///
  /// In en, this message translates to:
  /// **'Free neural engines (Kokoro, Piper, Sherpa-ONNX, RHVoice) are not bundled in V1. The provider interface is ready for them, and none are shown as installed.'**
  String get voicePacksBody;

  /// No description provided for @voicePreviewStarted.
  ///
  /// In en, this message translates to:
  /// **'Playing voice preview'**
  String get voicePreviewStarted;

  /// No description provided for @voiceEngineLabel.
  ///
  /// In en, this message translates to:
  /// **'Engine'**
  String get voiceEngineLabel;

  /// No description provided for @voiceQualityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get voiceQualityLabel;

  /// No description provided for @voiceLatencyLabel.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get voiceLatencyLabel;

  /// No description provided for @defaultVoiceName.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get defaultVoiceName;

  /// No description provided for @savedTitle.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedTitle;

  /// No description provided for @savedMeditations.
  ///
  /// In en, this message translates to:
  /// **'Meditations'**
  String get savedMeditations;

  /// No description provided for @savedAffirmations.
  ///
  /// In en, this message translates to:
  /// **'Affirmations'**
  String get savedAffirmations;

  /// No description provided for @savedCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom Sessions'**
  String get savedCustom;

  /// No description provided for @savedScripts.
  ///
  /// In en, this message translates to:
  /// **'Imported Scripts'**
  String get savedScripts;

  /// No description provided for @savedDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get savedDownloads;

  /// No description provided for @emptySavedMeditations.
  ///
  /// In en, this message translates to:
  /// **'No saved meditations yet.'**
  String get emptySavedMeditations;

  /// No description provided for @emptySavedAffirmations.
  ///
  /// In en, this message translates to:
  /// **'No favourite affirmations yet.'**
  String get emptySavedAffirmations;

  /// No description provided for @emptySavedCustom.
  ///
  /// In en, this message translates to:
  /// **'Create a custom session in Script Studio to see it here.'**
  String get emptySavedCustom;

  /// No description provided for @emptySavedScripts.
  ///
  /// In en, this message translates to:
  /// **'No imported scripts yet. Use Script Studio to import.'**
  String get emptySavedScripts;

  /// No description provided for @emptyDownloads.
  ///
  /// In en, this message translates to:
  /// **'No voice packs downloaded. Device voices are managed in Android settings.'**
  String get emptyDownloads;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & Settings'**
  String get profileTitle;

  /// No description provided for @localProfile.
  ///
  /// In en, this message translates to:
  /// **'Personal Sanctuary · Local Profile'**
  String get localProfile;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @switchLang.
  ///
  /// In en, this message translates to:
  /// **'Switch EN / HI'**
  String get switchLang;

  /// No description provided for @languageChangedHi.
  ///
  /// In en, this message translates to:
  /// **'भाषा हिन्दी में बदली गई'**
  String get languageChangedHi;

  /// No description provided for @languageChangedEn.
  ///
  /// In en, this message translates to:
  /// **'Language set to English'**
  String get languageChangedEn;

  /// No description provided for @voiceLibraryNarration.
  ///
  /// In en, this message translates to:
  /// **'Voice Library & Narration'**
  String get voiceLibraryNarration;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @appearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Midnight Dreamscape / Soft Dusk'**
  String get appearanceSubtitle;

  /// No description provided for @toggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Toggle'**
  String get toggleLabel;

  /// No description provided for @duskActive.
  ///
  /// In en, this message translates to:
  /// **'Soft Dusk palette active'**
  String get duskActive;

  /// No description provided for @midnightActive.
  ///
  /// In en, this message translates to:
  /// **'Midnight Dreamscape active'**
  String get midnightActive;

  /// No description provided for @gentleReminders.
  ///
  /// In en, this message translates to:
  /// **'Gentle Reminders'**
  String get gentleReminders;

  /// No description provided for @remindersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet evening check-in at 9:30 PM'**
  String get remindersSubtitle;

  /// No description provided for @remindersOn.
  ///
  /// In en, this message translates to:
  /// **'Gentle evening reminder enabled'**
  String get remindersOn;

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders paused'**
  String get remindersOff;

  /// No description provided for @privacyLocalData.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Local Data'**
  String get privacyLocalData;

  /// No description provided for @privacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scripts and journals stay on your device'**
  String get privacySubtitle;

  /// No description provided for @privacyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Local Sanctuary'**
  String get privacyDialogTitle;

  /// No description provided for @privacyDialogBody.
  ///
  /// In en, this message translates to:
  /// **'LUNARA keeps your custom scripts, affirmations, mood check-ins, and listening history on this device only. There is no account, no advertising, no subscription, and no cloud server. Internet is used only if you choose to download a voice pack.'**
  String get privacyDialogBody;

  /// No description provided for @understood.
  ///
  /// In en, this message translates to:
  /// **'Understood'**
  String get understood;

  /// No description provided for @minutesStat.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get minutesStat;

  /// No description provided for @sessionsStat.
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsStat;

  /// No description provided for @quietDaysStat.
  ///
  /// In en, this message translates to:
  /// **'Quiet Days'**
  String get quietDaysStat;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get nameLabel;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Listening history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sessions completed yet.'**
  String get historyEmpty;

  /// No description provided for @audioSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio settings'**
  String get audioSettings;

  /// No description provided for @narrationSettings.
  ///
  /// In en, this message translates to:
  /// **'Narration settings'**
  String get narrationSettings;

  /// No description provided for @voiceVolume.
  ///
  /// In en, this message translates to:
  /// **'Voice volume'**
  String get voiceVolume;

  /// No description provided for @ambienceVolume.
  ///
  /// In en, this message translates to:
  /// **'Ambience volume'**
  String get ambienceVolume;

  /// No description provided for @musicVolume.
  ///
  /// In en, this message translates to:
  /// **'Music volume'**
  String get musicVolume;

  /// No description provided for @narrationSpeed.
  ///
  /// In en, this message translates to:
  /// **'Narration speed'**
  String get narrationSpeed;

  /// No description provided for @pitchLabel.
  ///
  /// In en, this message translates to:
  /// **'Pitch'**
  String get pitchLabel;

  /// No description provided for @dailyGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal goal'**
  String get dailyGoalTitle;

  /// No description provided for @dailyGoalLabel.
  ///
  /// In en, this message translates to:
  /// **'Daily goal (minutes, optional)'**
  String get dailyGoalLabel;

  /// No description provided for @reminderTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTimeLabel;

  /// No description provided for @notificationsPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification permission is off. Enable it in Android settings to receive reminders.'**
  String get notificationsPermissionDenied;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'LUNARA is free, with no ads, no subscriptions, and no login. Version {version}.'**
  String aboutBody(String version);

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @minutesCompleted.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesCompleted(int n);

  /// No description provided for @deleteEntry.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteEntry;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @quickBreathTitle.
  ///
  /// In en, this message translates to:
  /// **'4 · 4 · 6 Calm Breath'**
  String get quickBreathTitle;

  /// No description provided for @quickBreathBody.
  ///
  /// In en, this message translates to:
  /// **'Inhale for 4 seconds, hold gently for 4, and exhale slowly for 6.'**
  String get quickBreathBody;

  /// No description provided for @breathe.
  ///
  /// In en, this message translates to:
  /// **'Breathe'**
  String get breathe;

  /// No description provided for @breathingTitle.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get breathingTitle;

  /// No description provided for @inhale.
  ///
  /// In en, this message translates to:
  /// **'Inhale'**
  String get inhale;

  /// No description provided for @hold.
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get hold;

  /// No description provided for @exhale.
  ///
  /// In en, this message translates to:
  /// **'Exhale'**
  String get exhale;

  /// No description provided for @inhaleSeconds.
  ///
  /// In en, this message translates to:
  /// **'Inhale (seconds)'**
  String get inhaleSeconds;

  /// No description provided for @holdSeconds.
  ///
  /// In en, this message translates to:
  /// **'Hold (seconds)'**
  String get holdSeconds;

  /// No description provided for @exhaleSeconds.
  ///
  /// In en, this message translates to:
  /// **'Exhale (seconds)'**
  String get exhaleSeconds;

  /// No description provided for @cyclesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cycles'**
  String get cyclesLabel;

  /// No description provided for @startBreathing.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startBreathing;

  /// No description provided for @stopBreathing.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopBreathing;

  /// No description provided for @breathingComplete.
  ///
  /// In en, this message translates to:
  /// **'Breathing practice complete.'**
  String get breathingComplete;

  /// No description provided for @withNarration.
  ///
  /// In en, this message translates to:
  /// **'Voice cues'**
  String get withNarration;

  /// No description provided for @withAmbience.
  ///
  /// In en, this message translates to:
  /// **'Ambience'**
  String get withAmbience;

  /// No description provided for @silentTimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Silent Meditation Timer'**
  String get silentTimerTitle;

  /// No description provided for @silentTimerDesc.
  ///
  /// In en, this message translates to:
  /// **'A quiet timer for unguided sitting.'**
  String get silentTimerDesc;

  /// No description provided for @startTimer.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get startTimer;

  /// No description provided for @pauseTimer.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseTimer;

  /// No description provided for @resumeTimer.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeTimer;

  /// No description provided for @resetTimer.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get resetTimer;

  /// No description provided for @timerDone.
  ///
  /// In en, this message translates to:
  /// **'Timer complete. Take your time.'**
  String get timerDone;

  /// No description provided for @quickCalmLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick calm · 2 min breath'**
  String get quickCalmLabel;

  /// No description provided for @breathingDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get breathingDurationLabel;

  /// No description provided for @startBreathingSession.
  ///
  /// In en, this message translates to:
  /// **'Start breathing'**
  String get startBreathingSession;

  /// No description provided for @secondsShort.
  ///
  /// In en, this message translates to:
  /// **'sec'**
  String get secondsShort;

  /// No description provided for @genericError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get genericError;

  /// No description provided for @audioError.
  ///
  /// In en, this message translates to:
  /// **'Could not start audio playback.'**
  String get audioError;

  /// No description provided for @noAmbience.
  ///
  /// In en, this message translates to:
  /// **'No ambience'**
  String get noAmbience;

  /// No description provided for @noMusic.
  ///
  /// In en, this message translates to:
  /// **'No music'**
  String get noMusic;

  /// No description provided for @voiceSample.
  ///
  /// In en, this message translates to:
  /// **'Take a slow breath in, and let your shoulders soften.'**
  String get voiceSample;

  /// No description provided for @packNotIncluded.
  ///
  /// In en, this message translates to:
  /// **'Not included in V1'**
  String get packNotIncluded;

  /// No description provided for @openInStudio.
  ///
  /// In en, this message translates to:
  /// **'Open in Studio'**
  String get openInStudio;

  /// No description provided for @deleteSegment.
  ///
  /// In en, this message translates to:
  /// **'Delete segment'**
  String get deleteSegment;

  /// No description provided for @customVisualizationSaved.
  ///
  /// In en, this message translates to:
  /// **'Custom visualization saved'**
  String get customVisualizationSaved;

  /// No description provided for @visualizationPromptLabel.
  ///
  /// In en, this message translates to:
  /// **'What would you like to visualize?'**
  String get visualizationPromptLabel;

  /// No description provided for @timerLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Timer length (minutes)'**
  String get timerLengthLabel;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated'**
  String get nameUpdated;

  /// No description provided for @editName.
  ///
  /// In en, this message translates to:
  /// **'Edit name'**
  String get editName;

  /// No description provided for @goalNone.
  ///
  /// In en, this message translates to:
  /// **'No goal'**
  String get goalNone;

  /// No description provided for @voiceDefaultOption.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get voiceDefaultOption;

  /// No description provided for @reminderTimeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder time updated'**
  String get reminderTimeUpdated;

  /// No description provided for @breathingStopped.
  ///
  /// In en, this message translates to:
  /// **'Breathing practice stopped'**
  String get breathingStopped;

  /// No description provided for @reminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Take a slow breath. Your quiet space is ready.'**
  String get reminderNotificationBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
