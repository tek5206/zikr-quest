import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/goal_targets.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';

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
    bool allowClear = false,
    VoidCallback? onClear,
  }) async {
    final lang = ref.read(languageProvider);
    final controller = TextEditingController(text: initial > 0 ? initial.toString() : '');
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
          if (allowClear && initial > 0)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onClear?.call();
              },
              child: Text(S.t(lang, 'clearGoal')),
            ),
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

  void _setDhikrTarget(WidgetRef ref, String dhikrId, int? target) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final current = ref.read(targetsProvider).asData?.value ?? const GoalTargets();
    final updated = current.withDhikrTarget(dhikrId, target);
    ref.read(firestoreRepositoryProvider).updateTargets(uid, updated);
  }

  String _label(Dhikr dhikr, AppLanguage lang) {
    final translit = ContentTranslations.dhikrTransliteration(dhikr, lang);
    return translit.isEmpty ? dhikr.arabic : translit;
  }

  /// Lets the user pick one of the dhikrs that doesn't yet have a per-dhikr
  /// goal, then immediately prompts for its daily target.
  Future<void> _addDhikrGoal(
    BuildContext context,
    WidgetRef ref, {
    required List<Dhikr> candidates,
  }) async {
    final lang = ref.read(languageProvider);
    final chosen = await showModalBottomSheet<Dhikr>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        expand: false,
        builder: (ctx, scrollController) => ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: candidates.length,
          itemBuilder: (ctx, i) {
            final dhikr = candidates[i];
            return ListTile(
              title: Text(_label(dhikr, lang)),
              onTap: () => Navigator.of(ctx).pop(dhikr),
            );
          },
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;
    await _editTarget(
      context,
      ref,
      label: '${S.t(lang, 'dailyTarget')} — ${_label(chosen, lang)}',
      initial: 0,
      onSave: (v) => _setDhikrTarget(ref, chosen.id, v),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(badgeStatsProvider);
    final lang = ref.watch(languageProvider);
    final targets = ref.watch(targetsProvider).asData?.value ?? const GoalTargets();
    final repo = ref.watch(dhikrRepositoryProvider);
    final dhikrs = ref.watch(dhikrListProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'myGoals')))),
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
          const SizedBox(height: 24),
          Text(
            S.t(lang, 'perDhikrGoalsSection'),
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            S.t(lang, 'perDhikrGoalsHint'),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 10),
          ...dhikrs.where((d) => (targets.dhikrTargets[d.id] ?? 0) > 0).map((dhikr) {
            final target = targets.dhikrTargets[dhikr.id]!;
            final today = repo.todayFor(dhikr.id);
            final label = _label(dhikr, lang);
            return _GoalProgressTile(
              label: label,
              current: today,
              target: target,
              onEdit: () => _editTarget(
                context,
                ref,
                label: '${S.t(lang, 'dailyTarget')} — $label',
                initial: target,
                allowClear: true,
                onSave: (v) => _setDhikrTarget(ref, dhikr.id, v),
                onClear: () => _setDhikrTarget(ref, dhikr.id, null),
              ),
            );
          }),
          Builder(builder: (context) {
            final candidates =
                dhikrs.where((d) => (targets.dhikrTargets[d.id] ?? 0) <= 0).toList();
            return OutlinedButton.icon(
              onPressed: candidates.isEmpty
                  ? null
                  : () => _addDhikrGoal(context, ref, candidates: candidates),
              icon: const Icon(Icons.add),
              label: Text(S.t(lang, 'addDhikrGoal')),
            );
          }),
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
                // Same convention as the per-dhikr goal bars on Home:
                // in-progress stays the theme's gold, reached switches to
                // the brand's sage green instead of a generic Material one.
                color: complete ? AppTheme.sage : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
