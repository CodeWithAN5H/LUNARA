import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;

import '../db/app_database.dart';
import '../models/models.dart';

/// Single source of truth for local user data: preferences (SharedPreferences)
/// and structured records (SQLite). Notifies listeners after every change.
class LunaraRepository extends ChangeNotifier {
  SharedPreferences? _prefs;

  bool _initialized = false;
  bool get initialized => _initialized;

  // Preferences
  bool onboarded = false;
  String language = 'en';
  String theme = 'midnight';
  String? mood;
  List<String> goals = <String>[];
  String profileName = 'Ananya';
  String selectedVoiceId = '';
  String selectedVoiceLabel = '';
  bool remindersEnabled = false;
  int reminderHour = 21;
  int reminderMinute = 30;
  double narrationSpeed = 0.9;
  double pitch = 1.0;
  double voiceVolume = 0.8;
  double ambienceVolume = 0.55;
  double musicVolume = 0.35;
  int? dailyGoalMinutes;
  String lastSessionId = 'midnight-lake-drift';
  String reminderTitle = '';
  String reminderBody = '';

  // Database backed
  Set<String> savedSessionIds = <String>{};
  Set<String> favouriteAffirmationIds = <String>{};
  Set<String> downloadedVoiceIds = <String>{};
  List<PersonalAffirmation> personalAffirmations = <PersonalAffirmation>[];
  List<GratitudeNote> gratitudeNotes = <GratitudeNote>[];
  List<CustomSession> customSessions = <CustomSession>[];
  List<ImportedScript> importedScripts = <ImportedScript>[];
  List<HistoryEntry> history = <HistoryEntry>[];

  // Computed progress
  int get totalMinutes {
    final secs = history.fold<int>(0, (acc, e) => acc + (e.completed ? e.seconds : 0));
    return secs ~/ 60;
  }

  int get sessionsCompleted => history.where((e) => e.completed).length;

  int get quietDays {
    final days = <String>{};
    for (final e in history) {
      if (!e.completed) continue;
      final d = e.playedAt;
      days.add('${d.year}-${d.month}-${d.day}');
    }
    return days.length;
  }

  int get todayMinutes {
    final now = DateTime.now();
    final secs = history
        .where((e) => e.completed && _sameDay(e.playedAt, now))
        .fold<int>(0, (acc, e) => acc + e.seconds);
    return secs ~/ 60;
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  Future<void> init() async {
    if (_initialized) return;
    _prefs = await SharedPreferences.getInstance();
    _loadPrefs();
    await _loadDatabase();
    _initialized = true;
    notifyListeners();
  }

  void _loadPrefs() {
    final p = _prefs!;
    onboarded = p.getBool('onboarded') ?? false;
    language = p.getString('language') ?? 'en';
    theme = p.getString('theme') ?? 'midnight';
    mood = p.getString('mood');
    goals = p.getStringList('goals') ?? <String>[];
    profileName = p.getString('profile_name') ?? 'Ananya';
    selectedVoiceId = p.getString('selected_voice_id') ?? '';
    selectedVoiceLabel = p.getString('selected_voice_label') ?? '';
    remindersEnabled = p.getBool('reminders_enabled') ?? false;
    reminderHour = p.getInt('reminder_hour') ?? 21;
    reminderMinute = p.getInt('reminder_minute') ?? 30;
    narrationSpeed = p.getDouble('narration_speed') ?? 0.9;
    pitch = p.getDouble('pitch') ?? 1.0;
    voiceVolume = p.getDouble('voice_volume') ?? 0.8;
    ambienceVolume = p.getDouble('ambience_volume') ?? 0.55;
    musicVolume = p.getDouble('music_volume') ?? 0.35;
    dailyGoalMinutes = p.getInt('daily_goal_minutes');
    lastSessionId = p.getString('last_session_id') ?? 'midnight-lake-drift';
    reminderTitle = p.getString('reminder_title') ?? '';
    reminderBody = p.getString('reminder_body') ?? '';
  }

  Future<void> _loadDatabase() async {
    final db = await AppDatabase.instance.open();
    final saved = await db.query('saved_sessions');
    savedSessionIds = saved.map((r) => r['session_id'] as String).toSet();

    final favs = await db.query('favourite_affirmations');
    favouriteAffirmationIds = favs.map((r) => r['affirmation_id'] as String).toSet();

    final downloads = await db.query('downloaded_voices');
    downloadedVoiceIds = downloads.map((r) => r['id'] as String).toSet();

    final personal = await db.query('personal_affirmations', orderBy: 'created_at DESC');
    personalAffirmations = personal.map(PersonalAffirmation.fromMap).toList();

    final gratitude = await db.query('gratitude_notes', orderBy: 'created_at DESC');
    gratitudeNotes = gratitude.map(GratitudeNote.fromMap).toList();

    final customs = await db.query('custom_sessions', orderBy: 'created_at DESC');
    customSessions = customs.map(CustomSession.fromMap).toList();

    final scripts = await db.query('imported_scripts', orderBy: 'created_at DESC');
    importedScripts = scripts.map(ImportedScript.fromMap).toList();

    final hist = await db.query('history', orderBy: 'played_at DESC', limit: 100);
    history = hist.map(HistoryEntry.fromMap).toList();
  }

  Future<void> _setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  Future<void> completeOnboarding() async {
    onboarded = true;
    await _setBool('onboarded', true);
    notifyListeners();
  }

  Future<void> setLanguage(String lang) async {
    if (language == lang) return;
    language = lang;
    await _prefs?.setString('language', lang);
    notifyListeners();
  }

  Future<void> setTheme(String value) async {
    theme = value;
    await _prefs?.setString('theme', value);
    notifyListeners();
  }

  Future<void> setMood(String? value) async {
    mood = value;
    if (value == null) {
      await _prefs?.remove('mood');
    } else {
      await _prefs?.setString('mood', value);
    }
    notifyListeners();
  }

  Future<void> setGoals(List<String> value) async {
    goals = value;
    await _prefs?.setStringList('goals', value);
    notifyListeners();
  }

  Future<void> setProfileName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    profileName = trimmed;
    await _prefs?.setString('profile_name', trimmed);
    notifyListeners();
  }

  Future<void> setSelectedVoice(String id, String label) async {
    selectedVoiceId = id;
    selectedVoiceLabel = label;
    await _prefs?.setString('selected_voice_id', id);
    await _prefs?.setString('selected_voice_label', label);
    notifyListeners();
  }

  Future<void> setNarrationSpeed(double value) async {
    narrationSpeed = value.clamp(0.5, 1.4);
    await _prefs?.setDouble('narration_speed', narrationSpeed);
    notifyListeners();
  }

  Future<void> setPitch(double value) async {
    pitch = value.clamp(0.6, 1.6);
    await _prefs?.setDouble('pitch', pitch);
    notifyListeners();
  }

  Future<void> setVoiceVolume(double value) async {
    voiceVolume = value.clamp(0, 1);
    await _prefs?.setDouble('voice_volume', voiceVolume);
    notifyListeners();
  }

  Future<void> setAmbienceVolume(double value) async {
    ambienceVolume = value.clamp(0, 1);
    await _prefs?.setDouble('ambience_volume', ambienceVolume);
    notifyListeners();
  }

  Future<void> setMusicVolume(double value) async {
    musicVolume = value.clamp(0, 1);
    await _prefs?.setDouble('music_volume', musicVolume);
    notifyListeners();
  }

  Future<void> setDailyGoal(int? minutes) async {
    dailyGoalMinutes = minutes;
    if (minutes == null) {
      await _prefs?.remove('daily_goal_minutes');
    } else {
      await _prefs?.setInt('daily_goal_minutes', minutes);
    }
    notifyListeners();
  }

  Future<void> setReminders({
    required bool enabled,
    int? hour,
    int? minute,
  }) async {
    remindersEnabled = enabled;
    if (hour != null) reminderHour = hour;
    if (minute != null) reminderMinute = minute;
    await _prefs?.setBool('reminders_enabled', enabled);
    await _prefs?.setInt('reminder_hour', reminderHour);
    await _prefs?.setInt('reminder_minute', reminderMinute);
    notifyListeners();
  }

  Future<void> setReminderContent(String title, String body) async {
    reminderTitle = title;
    reminderBody = body;
    await _prefs?.setString('reminder_title', title);
    await _prefs?.setString('reminder_body', body);
    notifyListeners();
  }

  Future<void> setLastSession(String id) async {
    lastSessionId = id;
    await _prefs?.setString('last_session_id', id);
    notifyListeners();
  }

  Future<void> toggleSavedSession(String sessionId) async {
    final db = await AppDatabase.instance.open();
    if (savedSessionIds.contains(sessionId)) {
      savedSessionIds.remove(sessionId);
      await db.delete('saved_sessions', where: 'session_id = ?', whereArgs: [sessionId]);
    } else {
      savedSessionIds.add(sessionId);
      await db.insert(
        'saved_sessions',
        {'session_id': sessionId, 'saved_at': DateTime.now().millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    notifyListeners();
  }

  bool isSaved(String sessionId) => savedSessionIds.contains(sessionId);

  Future<void> addHistory({
    required String sessionId,
    required String title,
    required String category,
    required int seconds,
    required bool completed,
  }) async {
    final db = await AppDatabase.instance.open();
    final playedAt = DateTime.now();
    final id = await db.insert('history', {
      'session_id': sessionId,
      'title': title,
      'category': category,
      'seconds': seconds,
      'completed': completed ? 1 : 0,
      'played_at': playedAt.millisecondsSinceEpoch,
    });
    history.insert(
      0,
      HistoryEntry(
        id: id,
        sessionId: sessionId,
        title: title,
        category: category,
        seconds: seconds,
        completed: completed,
        playedAt: playedAt,
      ),
    );
    if (history.length > 100) history.removeRange(100, history.length);
    lastSessionId = sessionId;
    await _prefs?.setString('last_session_id', sessionId);
    notifyListeners();
  }

  Future<void> deleteHistoryEntry(int id) async {
    final db = await AppDatabase.instance.open();
    await db.delete('history', where: 'id = ?', whereArgs: [id]);
    history.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> clearHistory() async {
    final db = await AppDatabase.instance.open();
    await db.delete('history');
    history = [];
    notifyListeners();
  }

  Future<void> toggleFavouriteAffirmation(String affirmationId) async {
    final db = await AppDatabase.instance.open();
    if (favouriteAffirmationIds.contains(affirmationId)) {
      favouriteAffirmationIds.remove(affirmationId);
      await db.delete('favourite_affirmations', where: 'affirmation_id = ?', whereArgs: [affirmationId]);
    } else {
      favouriteAffirmationIds.add(affirmationId);
      await db.insert(
        'favourite_affirmations',
        {
          'id': affirmationId,
          'affirmation_id': affirmationId,
          'created_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    notifyListeners();
  }

  Future<void> addPersonalAffirmation(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final item = PersonalAffirmation(
      id: 'p-aff-${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      createdAt: DateTime.now(),
    );
    final db = await AppDatabase.instance.open();
    await db.insert('personal_affirmations', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    personalAffirmations.insert(0, item);
    favouriteAffirmationIds.add(item.id);
    await db.insert(
      'favourite_affirmations',
      {'id': item.id, 'affirmation_id': item.id, 'created_at': item.createdAt.millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    notifyListeners();
  }

  Future<void> addGratitudeNote(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final note = GratitudeNote(
      id: 'g-${DateTime.now().microsecondsSinceEpoch}',
      text: trimmed,
      createdAt: DateTime.now(),
    );
    final db = await AppDatabase.instance.open();
    await db.insert('gratitude_notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    gratitudeNotes.insert(0, note);
    notifyListeners();
  }

  Future<void> deleteGratitudeNote(String id) async {
    final db = await AppDatabase.instance.open();
    await db.delete('gratitude_notes', where: 'id = ?', whereArgs: [id]);
    gratitudeNotes.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  Future<CustomSession> saveCustomSession(CustomSession session) async {
    final db = await AppDatabase.instance.open();
    await db.insert('custom_sessions', session.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    customSessions.removeWhere((s) => s.id == session.id);
    customSessions.insert(0, session);
    if (!savedSessionIds.contains(session.id)) {
      savedSessionIds.add(session.id);
      await db.insert(
        'saved_sessions',
        {'session_id': session.id, 'saved_at': session.createdAt.millisecondsSinceEpoch},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    notifyListeners();
    return session;
  }

  Future<void> deleteCustomSession(String id) async {
    final db = await AppDatabase.instance.open();
    await db.delete('custom_sessions', where: 'id = ?', whereArgs: [id]);
    await db.delete('saved_sessions', where: 'session_id = ?', whereArgs: [id]);
    customSessions.removeWhere((s) => s.id == id);
    savedSessionIds.remove(id);
    notifyListeners();
  }

  Future<void> addImportedScript(ImportedScript script) async {
    final db = await AppDatabase.instance.open();
    await db.insert('imported_scripts', script.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    importedScripts.removeWhere((s) => s.id == script.id);
    importedScripts.insert(0, script);
    notifyListeners();
  }

  Future<void> deleteImportedScript(String id) async {
    final db = await AppDatabase.instance.open();
    await db.delete('imported_scripts', where: 'id = ?', whereArgs: [id]);
    importedScripts.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  CustomSession? customSessionById(String id) {
    for (final s in customSessions) {
      if (s.id == id) return s;
    }
    return null;
  }
}
