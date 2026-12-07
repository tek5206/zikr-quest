import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_badge.dart';
import '../models/goal_targets.dart';
import '../state/auth_providers.dart';
import '../state/profile_providers.dart';

/// Profil sekmesi: seri, günlük/haftalık/aylık hedef ilerlemesi (düzenlenebilir)
/// ve rozet koleksiyonu (kazanılanlar renkli, kilitli olanlar soluk).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(badgeStatsProvider);
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earned = earnedAsync.asData?.value ?? <String>{};
    final user = ref.watch(authStateChangesProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    child: Text(
                      (user?.email?.substring(0, 1) ?? '?').toUpperCase(),
                      style: const TextStyle(fontSize: 22),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.displayName ?? user?.email ?? 'Misafir',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text('🔥 ${stats.currentStreak} günlük seri'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text('Hedeflerim', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _GoalProgressTile(
            label: 'Günlük',
            current: stats.todayTotal,
            target: stats.dailyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: 'Günlük hedef',
              initial: stats.dailyTarget,
              onSave: (v) => _saveTargets(ref, daily: v),
            ),
          ),
          _GoalProgressTile(
            label: 'Haftalık',
            current: stats.weekTotal,
            target: stats.weeklyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: 'Haftalık hedef',
              initial: stats.weeklyTarget,
              onSave: (v) => _saveTargets(ref, weekly: v),
            ),
          ),
          _GoalProgressTile(
            label: 'Aylık',
            current: stats.monthTotal,
            target: stats.monthlyTarget,
            onEdit: () => _editTarget(
              context,
              ref,
              label: 'Aylık hedef',
              initial: stats.monthlyTarget,
              onSave: (v) => _saveTargets(ref, monthly: v),
            ),
          ),
          const SizedBox(height: 24),
          Text('Rozetler', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: allBadges.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, i) {
              final badge = allBadges[i];
              final isEarned = earned.contains(badge.id);
              return _BadgeTile(badge: badge, earned: isEarned);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _saveTargets(WidgetRef ref, {int? daily, int? weekly, int? monthly}) {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;
    final current =
        ref.read(targetsProvider).asData?.value ?? const GoalTargets();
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
    final controller = TextEditingController(text: initial.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(label),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(suffixText: 'zikir'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          FilledButton(
            onPressed: () {
              final v = int.tryParse(controller.text);
              Navigator.of(ctx).pop(v);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      onSave(result);
    }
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

class _BadgeTile extends StatelessWidget {
  final AppBadge badge;
  final bool earned;

  const _BadgeTile({required this.badge, required this.earned});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: earned ? 1.0 : 0.35,
      child: Card(
        color: earned
            ? Theme.of(context).colorScheme.primaryContainer
            : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(badge.emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Text(
                badge.title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 2),
              Text(
                badge.description,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
