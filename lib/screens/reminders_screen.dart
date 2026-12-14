import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/reminder.dart';
import '../state/locale_provider.dart';
import '../state/reminders_provider.dart';

/// Kullanıcının kendi ekleyip kaldırabildiği günlük hatırlatma saatleri.
/// Her saat ayrı bir yerel bildirim olarak kurulur (bkz. NotificationService).
class RemindersScreen extends ConsumerWidget {
  const RemindersScreen({super.key});

  Future<void> _addReminder(BuildContext context, WidgetRef ref) async {
    final lang = ref.read(languageProvider);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;

    final granted = await ref
        .read(remindersProvider.notifier)
        .addReminder(picked.hour, picked.minute);

    if (!granted && context.mounted) {
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(SnackBar(content: Text(S.t(lang, 'notificationPermissionDenied'))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final reminders = ref.watch(remindersProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'reminders'))),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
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
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    children: [
                      for (final reminder in reminders)
                        _ReminderTile(reminder: reminder),
                    ],
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: FilledButton.icon(
              onPressed: () => _addReminder(context, ref),
              icon: const Icon(Icons.add_alarm),
              label: Text(S.t(lang, 'addReminder')),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderTile extends ConsumerWidget {
  final Reminder reminder;
  const _ReminderTile({required this.reminder});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final time = TimeOfDay(hour: reminder.hour, minute: reminder.minute);
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.notifications_active_outlined),
        title: Text(
          time.format(context),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: reminder.enabled,
              onChanged: (value) =>
                  ref.read(remindersProvider.notifier).setEnabled(reminder.id, value),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => ref.read(remindersProvider.notifier).removeReminder(reminder.id),
            ),
          ],
        ),
      ),
    );
  }
}
