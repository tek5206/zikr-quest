import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_repository.dart';
import '../models/dhikr.dart';
import '../state/auth_providers.dart';
import '../state/providers.dart';
import 'counter_screen.dart';
import 'profile_screen.dart';

/// Zikir seçim ekranı: kullanıcı bir zikre dokunup sayaca geçer.
/// v1: basit liste. UI polish aşamasında kart/ızgara tasarımına geçilecek.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dhikrs = ref.watch(dhikrListProvider);
    final streak = ref.watch(streakProvider);
    final repo = ref.watch(dhikrRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Zikr Quest'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.local_fire_department, size: 20),
                  const SizedBox(width: 4),
                  Text('${streak.current}'),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Profil',
            icon: const Icon(Icons.person_outline),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            tooltip: 'Çıkış yap',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dhikrs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final dhikr = dhikrs[index];
          final total = repo.totalFor(dhikr.id);
          final today = repo.todayFor(dhikr.id);
          return _DhikrCard(dhikr: dhikr, total: total, today: today);
        },
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  final Dhikr dhikr;
  final int total;
  final int today;

  const _DhikrCard({
    required this.dhikr,
    required this.total,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          dhikr.transliteration,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        subtitle: Text(dhikr.meaningTr),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('Bugün: $today'),
            Text(
              'Toplam: $total',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
          );
        },
      ),
    );
  }
}
