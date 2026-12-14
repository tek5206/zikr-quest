import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../state/auth_providers.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/reminders_provider.dart';
import '../state/sound_haptic_providers.dart';
import '../state/theme_mode_provider.dart';
import '../theme/app_theme.dart';
import 'about_screen.dart';
import 'auth/login_screen.dart';
import 'badges_screen.dart';
import 'favorites_screen.dart';
import 'goals_screen.dart';
import 'privacy_screen.dart';
import 'profile_edit_screen.dart';
import 'reminders_screen.dart';
import 'stats_screen.dart';

/// The app's Settings hub: account, preferences, activity (goals, badges,
/// favorites) and about/legal — one menu, each row opening its own screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showLanguagePicker(BuildContext context, WidgetRef ref, AppLanguage lang) async {
    final selected = await showModalBottomSheet<AppLanguage>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(S.t(lang, 'chooseLanguage'), style: Theme.of(ctx).textTheme.titleMedium),
            ),
            ...AppLanguage.values.map((l) {
              final isSelected = l == lang;
              return ListTile(
                title: Text('${l.nativeName} (${l.englishName})'),
                trailing: isSelected ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary) : null,
                onTap: () => Navigator.of(ctx).pop(l),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (selected != null) {
      ref.read(languageProvider.notifier).setLanguage(selected);
    }
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref, AppLanguage lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'logout')),
        content: Text(S.t(lang, 'logoutConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'logout')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final themeMode = ref.watch(appThemeModeProvider);
    final soundEnabled = ref.watch(soundEnabledProvider);
    final hapticEnabled = ref.watch(hapticEnabledProvider);
    final stats = ref.watch(badgeStatsProvider);
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earnedCount = earnedAsync.asData?.value.length ?? 0;
    final favoriteCount = ref.watch(favoritesProvider).length;
    final reminderCount = ref.watch(remindersProvider).length;
    final isGuest = ref.watch(isGuestProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.asData?.value;
    final displayName = profile?.displayName?.isNotEmpty == true
        ? profile!.displayName!
        : (profile?.email ?? S.t(lang, 'guest'));
    final initial = displayName.isNotEmpty ? displayName.substring(0, 1).toUpperCase() : '?';

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: AppTheme.navy,
                child: Text(initial, style: const TextStyle(fontSize: 20, color: Colors.white)),
              ),
              title: Text(displayName, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text(S.t(lang, 'dayStreak', {'n': '${stats.currentStreak}'})),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ProfileEditScreen()),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(S.t(lang, 'preferences')),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(S.t(lang, 'language')),
                  subtitle: Text(lang.nativeName),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLanguagePicker(context, ref, lang),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: Icon(
                    themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: Text(S.t(lang, 'darkMode')),
                  value: themeMode == ThemeMode.dark,
                  onChanged: (value) => ref
                      .read(appThemeModeProvider.notifier)
                      .setThemeMode(value ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: Text(S.t(lang, 'soundEffects')),
                  subtitle: Text(S.t(lang, 'soundEffectsSubtitle')),
                  value: soundEnabled,
                  onChanged: (value) =>
                      ref.read(soundEnabledProvider.notifier).setEnabled(value),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration),
                  title: Text(S.t(lang, 'hapticFeedback')),
                  subtitle: Text(S.t(lang, 'hapticFeedbackSubtitle')),
                  value: hapticEnabled,
                  onChanged: (value) =>
                      ref.read(hapticEnabledProvider.notifier).setEnabled(value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(S.t(lang, 'activitySection')),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bar_chart_outlined),
                  title: Text(S.t(lang, 'statsTitle')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const StatsScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(S.t(lang, 'myGoals')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const GoalsScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.military_tech_outlined),
                  title: Text(S.t(lang, 'badges')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$earnedCount/${allBadges.length}'),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const BadgesScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_border),
                  title: Text(S.t(lang, 'favorites')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$favoriteCount'),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_outlined),
                  title: Text(S.t(lang, 'reminders')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$reminderCount'),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RemindersScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _SectionLabel(S.t(lang, 'aboutSection')),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(S.t(lang, 'aboutApp')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AboutScreen()),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(S.t(lang, 'privacy')),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrivacyScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          if (isGuest)
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: Icon(Icons.person_add_alt_1, color: Theme.of(context).colorScheme.primary),
                title: Text(S.t(lang, 'createAccountButton')),
                subtitle: Text(S.t(lang, 'guestAccountSubtitle')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                ),
              ),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: Text(S.t(lang, 'logout'), style: const TextStyle(color: Colors.redAccent)),
                onTap: () => _confirmLogout(context, ref, lang),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.6,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
