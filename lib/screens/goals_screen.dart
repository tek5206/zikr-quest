import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/goal_targets.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';

/// Editable daily/weekly/monthly dhikr-count targets, with current progress
/// against each.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  void _saveTargets(WidgetRef ref, {int? daily, int? weekly, int? monthly}) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final current = ref.read(targetsProvider).asData?.value ?? const GoalTargets();
    final updated = current.copyWith(
      dailyTarget: daily,
      weeklyTarget: weekly,
      monthlyTarget: monthly,
    );
    ref.read(firestoreRepositoryProvider).updateTargets(uid, updated);
  }

  Future<void> _editTarget(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required int initial,
    required void Function(int) onSave,
  }) async {
    final lang = ref.read(languageProvider);
    final controller = TextEditingController(text: initial.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(suffixText: S.t(lang, 'dhikrUnit')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text);
              Navigator.of(ctx).pop(v);
            },
            child: Text(S.t(lang, 'save')),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      onSave(result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(badgeStatsProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'myGoals'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _GoalProgressTile(
            label: S.t(lang, 'daily'),
            current: stats.todayTotal,
            target: stats.dailyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'dailyTarget'),
              initial: stats.dailyTarget,
              onSave: (v) => _saveTargets(ref, daily: v),
            ),
          ),
          _GoalProgressTile(
            label: S.t(lang, 'weekly'),
            current: stats.weekTotal,
            target: stats.weeklyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'weeklyTarget'),
              initial: stats.weeklyTarget,
              onSave: (v) => _saveTargets(ref, weekly: v),
            ),
          ),
          _GoalProgressTile(
            label: S.t(lang, 'monthly'),
            current: stats.monthTotal,
            target: stats.monthlyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: S.t(lang, 'monthlyTarget'),
              initial: stats.monthlyTarget,
              onSave: (v) => _saveTargets(ref, monthly: v),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalProgressTile extends StatelessWidget {
  final String label;
  final int current;
  final int target;
  final VoidCallback onEdit;

  const _GoalProgressTile({
    required this.label,
    required this.current,
    required this.target,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target == 0 ? 0.0 : (current / target).clamp(0, 1).toDouble();
    final complete = current >= target && target > 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text('$current / $target'),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  onPressed: onEdit,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: complete ? Colors.green : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
