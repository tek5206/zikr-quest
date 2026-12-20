import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/reminder.dart';
import '../state/inactivity_reminder_provider.dart';
import '../state/locale_provider.dart';
import '../state/reminders_provider.dart';
import '../widgets/app_switch.dart';
import '../widgets/ltr_app_bar.dart';

String _formatTime(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

/// Kullanıcının kendi ekleyip kaldırabildiği günlük hatırlatma saatleri —
/// iOS'un Saat uygulamasındaki alarm listesine benzer bir düzen: üstte
/// Düzenle/Tamam ile silme modu, her satıra dokununca o saati değiştiren
/// bir saat tekerleği (CupertinoDatePicker) açılıyor.
class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});

  @override
  ConsumerState<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends ConsumerState<RemindersScreen> {
  bool _editing = false;

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openEditor({Reminder? existing}) async {
    final lang = ref.read(languageProvider);
    final initialHour = existing?.hour ?? TimeOfDay.now().hour;
    final initialMinute = existing?.minute ?? TimeOfDay.now().minute;

    final picked = await showModalBottomSheet<(int, int)>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _TimeEditorSheet(
        title: existing == null ? S.t(lang, 'addReminder') : S.t(lang, 'editReminder'),
        initialHour: initialHour,
        initialMinute: initialMinute,
      ),
    );
    if (picked == null) return;
    final (hour, minute) = picked;

    if (existing == null) {
      final granted = await ref.read(remindersProvider.notifier).addReminder(hour, minute);
      if (!granted) _showSnack(S.t(lang, 'notificationPermissionDenied'));
    } else {
      ref.read(remindersProvider.notifier).updateTime(existing.id, hour, minute);
    }
  }

  Future<void> _openInactivityTimeEditor() async {
    final lang = ref.read(languageProvider);
    final current = ref.read(inactivityReminderProvider);

    final picked = await showModalBottomSheet<(int, int)>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _TimeEditorSheet(
        title: S.t(lang, 'inactivityReminderSettingTitle'),
        initialHour: current.hour,
        initialMinute: current.minute,
      ),
    );
    if (picked == null) return;
    final (hour, minute) = picked;
    ref.read(inactivityReminderProvider.notifier).setTime(hour, minute);
  }

  Future<void> _toggleInactivityReminder(bool value) async {
    final lang = ref.read(languageProvider);
    final granted = await ref.read(inactivityReminderProvider.notifier).setEnabled(value);
    if (!granted) _showSnack(S.t(lang, 'notificationPermissionDenied'));
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final reminders = ref.watch(remindersProvider);
    final inactivitySettings = ref.watch(inactivityReminderProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        title: Text(S.t(lang, 'reminders')),
        actions: [
          if (reminders.isNotEmpty)
            TextButton(
              onPressed: () => setState(() => _editing = !_editing),
              child: Text(S.t(lang, _editing ? 'done' : 'edit')),
            ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openEditor(),
          ),
        ],
      )),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // "Hiç çekmediysen hatırlat" — kullanıcının aşağıda ekleyip
          // çıkardığı sabit saatli hatırlatma listesinden ayrı, TEK bir
          // ayar: varsayılan açık, o gün hiç zikir çekilmediyse seçilen
          // saatte bildirim gönderir (gerçek mantık DhikrRepository'de).
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(120),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.t(lang, 'inactivityReminderSettingTitle'),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                S.t(lang, 'inactivityReminderSettingSubtitle'),
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        AppSwitch(
                          value: inactivitySettings.enabled,
                          onChanged: _toggleInactivityReminder,
                        ),
                      ],
                    ),
                  ),
                  if (inactivitySettings.enabled) ...[
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    InkWell(
                      onTap: _openInactivityTimeEditor,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                S.t(lang, 'inactivityReminderTimeLabel'),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Text(
                              _formatTime(inactivitySettings.hour, inactivitySettings.minute),
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.chevron_right, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Text(
              S.t(lang, 'remindersScreenSubtitle'),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: reminders.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        S.t(lang, 'noRemindersYet'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: reminders.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 20),
                    itemBuilder: (context, index) {
                      final reminder = reminders[index];
                      return Dismissible(
                        key: ValueKey(reminder.id),
                        direction: DismissDirection.horizontal,
                        background: _SwipeDeleteBackground(alignment: Alignment.centerLeft),
                        secondaryBackground: _SwipeDeleteBackground(alignment: Alignment.centerRight),
                        onDismissed: (_) =>
                            ref.read(remindersProvider.notifier).removeReminder(reminder.id),
                        child: _ReminderRow(
                          reminder: reminder,
                          reminderLabel: S.t(lang, 'reminderLabel'),
                          editing: _editing,
                          onTap: () => _openEditor(existing: reminder),
                          onDelete: () =>
                              ref.read(remindersProvider.notifier).removeReminder(reminder.id),
                          onToggle: (value) =>
                              ref.read(remindersProvider.notifier).setEnabled(reminder.id, value),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SwipeDeleteBackground extends StatelessWidget {
  final Alignment alignment;

  const _SwipeDeleteBackground({required this.alignment});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.redAccent,
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  final Reminder reminder;
  final String reminderLabel;
  final bool editing;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggle;

  const _ReminderRow({
    required this.reminder,
    required this.reminderLabel,
    required this.editing,
    required this.onTap,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            if (editing) ...[
              IconButton(
                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 4),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatTime(reminder.hour, reminder.minute),
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w300,
                          color: reminder.enabled
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  Text(
                    reminderLabel,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (editing)
              const Icon(Icons.chevron_right)
            else
              AppSwitch(value: reminder.enabled, onChanged: onToggle),
          ],
        ),
      ),
    );
  }
}

/// iOS Saat uygulamasının "Edit Alarm" ekranına benzer: üstte kapat (X) /
/// kaydet (✓) düğmeleri, altında 24 saatlik iki sütunlu bir saat tekerleği.
class _TimeEditorSheet extends StatefulWidget {
  final String title;
  final int initialHour;
  final int initialMinute;

  const _TimeEditorSheet({
    required this.title,
    required this.initialHour,
    required this.initialMinute,
  });

  @override
  State<_TimeEditorSheet> createState() => _TimeEditorSheetState();
}

class _TimeEditorSheetState extends State<_TimeEditorSheet> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = DateTime(2024, 1, 1, widget.initialHour, widget.initialMinute);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
                  IconButton(
                    icon: Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary, size: 32),
                    onPressed: () =>
                        Navigator.of(context).pop((_selected.hour, _selected.minute)),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 220,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: Theme.of(context).brightness,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: true,
                  initialDateTime: _selected,
                  onDateTimeChanged: (value) => _selected = value,
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
