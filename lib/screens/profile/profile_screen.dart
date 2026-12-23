import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/lunara_theme.dart';
import '../../core/utils/l10n_helpers.dart';
import '../../core/widgets/lunara_widgets.dart';
import '../../data/models/models.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../state/providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Future<void> _toggleLanguage(AppLocalizations l) async {
    final repo = ref.read(repositoryProvider);
    final tts = ref.read(androidTtsProvider);
    final newLang = repo.language == 'en' ? 'hi' : 'en';
    await repo.setLanguage(newLang);
    await tts.ensureDefaultForLanguage(newLang);
    if (repo.selectedVoiceId.isNotEmpty || tts.selectedVoice != null) {
      final selected = tts.selectedVoice;
      if (selected != null) {
        await repo.setSelectedVoice(selected.id, selected.rawName.isEmpty ? l.defaultVoiceName : selected.rawName);
      }
    }
    final reminders = ref.read(reminderServiceProvider);
    if (repo.remindersEnabled) {
      final currentL = await _currentL10n();
      await repo.setReminderContent(currentL.gentleReminders, currentL.reminderNotificationBody);
      await reminders.scheduleDaily(
        hour: repo.reminderHour,
        minute: repo.reminderMinute,
        title: currentL.gentleReminders,
        body: currentL.reminderNotificationBody,
      );
    }
    if (mounted) {
      showLunaraToast(context, newLang == 'hi' ? l.languageChangedHi : l.languageChangedEn);
    }
  }

  Future<AppLocalizations> _currentL10n() async {
    final repo = ref.read(repositoryProvider);
    return AppLocalizations.delegate.load(Locale(repo.language));
  }

  Future<void> _toggleReminders(bool value, AppLocalizations l) async {
    final repo = ref.read(repositoryProvider);
    final reminders = ref.read(reminderServiceProvider);
    if (value) {
      final granted = await reminders.requestPermission();
      if (!granted) {
        if (mounted) showLunaraToast(context, l.notificationsPermissionDenied);
        return;
      }
      final title = l.gentleReminders;
      final body = l.reminderNotificationBody;
      await repo.setReminderContent(title, body);
      await reminders.scheduleDaily(
        hour: repo.reminderHour,
        minute: repo.reminderMinute,
        title: title,
        body: body,
      );
      await repo.setReminders(enabled: true);
    } else {
      await reminders.cancelDaily();
      await repo.setReminders(enabled: false);
    }
    if (mounted) showLunaraToast(context, value ? l.remindersOn : l.remindersOff);
  }

  Future<void> _pickReminderTime(AppLocalizations l) async {
    final repo = ref.read(repositoryProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: repo.reminderHour, minute: repo.reminderMinute),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          timePickerTheme: TimePickerThemeData(
            backgroundColor: context.palette.bgSecondary,
            dialBackgroundColor: context.palette.bgElevated,
            hourMinuteColor: context.palette.bgElevated,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked == null || !mounted) return;
    await repo.setReminders(
      enabled: repo.remindersEnabled,
      hour: picked.hour,
      minute: picked.minute,
    );
    if (repo.remindersEnabled) {
      await ref.read(reminderServiceProvider).scheduleDaily(
            hour: picked.hour,
            minute: picked.minute,
            title: l.gentleReminders,
            body: l.reminderNotificationBody,
          );
    }
    if (mounted) showLunaraToast(context, l.reminderTimeUpdated);
  }

  Future<void> _editName(AppLocalizations l) async {
    final repo = ref.read(repositoryProvider);
    final controller = TextEditingController(text: repo.profileName);
    final p = context.palette;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: p.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
          side: BorderSide(color: p.borderMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LunaraSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.editName, style: LunaraText.display(size: 23, color: p.textPrimary)),
              const SizedBox(height: 12),
              LunaraTextField(controller: controller, hint: l.nameLabel, autofocus: true),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  LunaraButton(
                    label: l.cancel,
                    small: true,
                    variant: LunaraButtonVariant.secondary,
                    onTap: () => Navigator.of(dialogContext).pop(),
                  ),
                  const SizedBox(width: 8),
                  LunaraButton(
                    label: l.save,
                    small: true,
                    onTap: () => Navigator.of(dialogContext).pop(controller.text),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      await repo.setProfileName(result);
      if (mounted) showLunaraToast(context, l.nameUpdated);
    }
  }

  void _showPrivacy(AppLocalizations l) {
    final p = context.palette;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: p.bgSecondary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LunaraSpace.radiusLg),
          side: BorderSide(color: p.borderMedium),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LunaraSpace.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.privacyDialogTitle, style: LunaraText.display(size: 23, color: p.textPrimary)),
              const SizedBox(height: 8),
              Text(l.privacyDialogBody, style: LunaraText.sans(size: 13.4, color: p.textSecondary, height: 1.6)),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: LunaraButton(
                  label: l.understood,
                  expanded: true,
                  onTap: () => Navigator.of(dialogContext).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');
  String _formatTimeOfDay(int h, int m) {
    final hour = h % 12 == 0 ? 12 : h % 12;
    final suffix = h < 12 ? 'AM' : 'PM';
    return '$hour:${_twoDigits(m)} $suffix';
  }


  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final player = ref.read(playerControllerProvider);
    final voiceLabel = repo.selectedVoiceLabel.isEmpty ? l.voiceDefaultOption : repo.selectedVoiceLabel;

    return ListView(
      padding: const EdgeInsets.fromLTRB(LunaraSpace.s4, LunaraSpace.s5, LunaraSpace.s4, LunaraSpace.s6),
      children: [
        ScreenHeader(title: l.profileTitle),

        // Local profile (no account, no login)
        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              Image.asset('assets/ui/logo/lunara-icon.png', width: 48, height: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(repo.profileName, style: LunaraText.sans(size: 16, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(l.localProfile, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
                  ],
                ),
              ),
              LunaraIconButton(
                icon: Icons.edit_outlined,
                semanticLabel: l.editName,
                onTap: () => _editName(l),
              ),
            ],
          ),
        ),

        // Stats
        Row(
          children: [
            Expanded(
              child: _StatCard(
                value: '${repo.totalMinutes}',
                label: l.minutesStat,
                color: p.accentPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                value: '${repo.sessionsCompleted}',
                label: l.sessionsStat,
                color: p.accentSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _StatCard(
                value: '${repo.quietDays}',
                label: l.quietDaysStat,
                color: p.accentLavender,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Settings list
        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 8),
          onTap: () => _toggleLanguage(l),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.languageLabel, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      repo.language == 'hi' ? l.languageHindi : l.languageEnglish,
                      style: LunaraText.sans(size: 12.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              LunaraBadge(label: l.switchLang),
            ],
          ),
        ),

        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 8),
          onTap: () => context.push('/voices'),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.voiceLibraryNarration, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      voiceLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LunaraText.sans(size: 12.5, color: p.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: p.textSecondary),
            ],
          ),
        ),

        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 8),
          onTap: () async {
            final next = repo.theme == 'midnight' ? 'dusk' : 'midnight';
            await repo.setTheme(next);
            if (context.mounted) {
              showLunaraToast(context, next == 'dusk' ? l.duskActive : l.midnightActive);
            }
          },
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.appearance, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(l.appearanceSubtitle, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
                  ],
                ),
              ),
              LunaraBadge(label: l.toggleLabel),
            ],
          ),
        ),

        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.gentleReminders, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(
                      '${l.remindersSubtitle.split(' at ').first} · ${_formatTimeOfDay(repo.reminderHour, repo.reminderMinute)}',
                      style: LunaraText.sans(size: 12.5, color: p.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () => _pickReminderTime(l),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(LunaraSpace.radiusPill),
                          border: Border.all(color: p.borderMedium),
                        ),
                        child: Text(
                          '${l.reminderTimeLabel}: ${_formatTimeOfDay(repo.reminderHour, repo.reminderMinute)}',
                          style: LunaraText.sans(size: 11.6, color: p.accentPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              LunaraToggle(
                value: repo.remindersEnabled,
                semanticLabel: l.gentleReminders,
                onChanged: (value) => _toggleReminders(value, l),
              ),
            ],
          ),
        ),

        SurfaceCard(
          margin: const EdgeInsets.only(bottom: 8),
          onTap: () => _showPrivacy(l),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.privacyLocalData, style: LunaraText.sans(size: 14.4, weight: FontWeight.w600, color: p.textPrimary)),
                    const SizedBox(height: 2),
                    Text(l.privacySubtitle, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
                  ],
                ),
              ),
              Text(l.info, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
            ],
          ),
        ),

        // Audio settings
        SectionHeader(title: l.audioSettings),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SliderRow(
                label: l.voiceVolume,
                value: repo.voiceVolume,
                onChanged: (v) {
                  repo.setVoiceVolume(v);
                  player.setVoiceVolume(v);
                },
              ),
              _SliderRow(
                label: l.ambienceVolume,
                value: repo.ambienceVolume,
                onChanged: (v) {
                  repo.setAmbienceVolume(v);
                  player.setAmbienceVolume(v);
                },
              ),
              _SliderRow(
                label: l.musicVolume,
                value: repo.musicVolume,
                onChanged: (v) {
                  repo.setMusicVolume(v);
                  player.setMusicVolume(v);
                },
              ),
            ],
          ),
        ),

        // Narration settings
        SectionHeader(title: l.narrationSettings),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SliderRow(
                label: l.narrationSpeed,
                valueLabel: '${repo.narrationSpeed.toStringAsFixed(2)}x',
                value: repo.narrationSpeed,
                min: 0.5,
                max: 1.4,
                onChanged: (v) {
                  repo.setNarrationSpeed(v);
                  player.setNarrationSpeed(v);
                },
              ),
              _SliderRow(
                label: l.pitchLabel,
                valueLabel: repo.pitch.toStringAsFixed(2),
                value: repo.pitch,
                min: 0.6,
                max: 1.6,
                onChanged: (v) => repo.setPitch(v),
              ),
            ],
          ),
        ),

        // Personal goal
        SectionHeader(title: l.dailyGoalTitle),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.dailyGoalLabel, style: LunaraText.sans(size: 12.5, color: p.textSecondary)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  LunaraChip(
                    label: l.goalNone,
                    active: repo.dailyGoalMinutes == null,
                    onTap: () => repo.setDailyGoal(null),
                  ),
                  for (final m in [5, 10, 15, 20, 30, 45, 60])
                    LunaraChip(
                      label: '$m ${l.minUnit}',
                      active: repo.dailyGoalMinutes == m,
                      onTap: () => repo.setDailyGoal(m),
                    ),
                ],
              ),
            ],
          ),
        ),

        // History & progress
        SectionHeader(
          title: l.historyTitle,
          actionLabel: repo.history.isEmpty ? null : l.clearHistory,
          onAction: repo.history.isEmpty
              ? null
              : () async {
                  final ok = await showLunaraConfirmDialog(
                    context: context,
                    title: l.clearHistory,
                    body: l.historyTitle,
                    confirmLabel: l.clearHistory,
                    cancelLabel: l.cancel,
                    destructive: true,
                  );
                  if (ok == true) {
                    await repo.clearHistory();
                    if (context.mounted) showLunaraToast(context, l.historyCleared);
                  }
                },
        ),
        if (repo.history.isEmpty)
          EmptyStateCard(message: l.historyEmpty)
        else
          for (final entry in repo.history.take(15)) _HistoryRow(entry: entry),

        // About
        SectionHeader(title: l.aboutTitle),
        SurfaceCard(
          child: Text(
            l.aboutBody('1.0.0'),
            style: LunaraText.sans(size: 12.8, color: p.textSecondary, height: 1.55),
          ),
        ),
      ],
    );
  }

}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label, required this.color});

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(value, style: LunaraText.display(size: 24, color: color)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: LunaraText.sans(size: 11.5, color: p.textSecondary)),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.valueLabel,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label, style: LunaraText.sans(size: 12.5, color: p.textSecondary))),
              Text(
                valueLabel ?? '${(value * 100).round()}%',
                style: LunaraText.sans(size: 11.8, color: p.textMuted),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends ConsumerWidget {
  const _HistoryRow({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final date = '${_two(entry.playedAt.day)}/${_two(entry.playedAt.month)}/${entry.playedAt.year} ${_two(entry.playedAt.hour)}:${_two(entry.playedAt.minute)}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SurfaceCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          entry.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LunaraText.sans(size: 13.4, weight: FontWeight.w600, color: p.textPrimary),
                        ),
                      ),
                      if (entry.completed) ...[
                        const SizedBox(width: 6),
                        LunaraBadge(label: l.completedBadge, tone: LunaraBadgeTone.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${categoryLabel(l, entry.sessionId.startsWith('breathing') ? 'breathing' : (entry.category == l.catAll ? 'meditation' : entry.category))} · ${l.minutesCompleted((entry.seconds / 60).round())} · $date',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LunaraText.sans(size: 11.4, color: p.textMuted),
                  ),
                ],
              ),
            ),
            LunaraIconButton(
              icon: Icons.delete_outline_rounded,
              size: 32,
              semanticLabel: l.delete,
              onTap: () => repo.deleteHistoryEntry(entry.id),
            ),
          ],
        ),
      ),
    );
  }

  static String _two(int n) => n.toString().padLeft(2, '0');
}
