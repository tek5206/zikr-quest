import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../state/auth_providers.dart';
import '../models/bead_skin.dart';
import '../state/bead_skin_provider.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/social_providers.dart';
import '../state/sound_haptic_providers.dart';
import '../state/theme_mode_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/app_switch.dart';
import '../widgets/initials_avatar.dart';
import 'about_screen.dart';
import 'auth/delete_account_screen.dart';
import 'auth/login_screen.dart';
import 'backup_screen.dart';
import 'badges_screen.dart';
import 'bead_skin_screen.dart';
import 'favorites_screen.dart';
import 'goals_screen.dart';
import 'prayer_settings_screen.dart';
import 'profile_edit_screen.dart';
import 'reminders_screen.dart';
import 'social_screen.dart';
import 'stats_screen.dart';
import 'support_screen.dart';

/// The app's Settings hub: account, preferences, activity (goals, badges,
/// favorites) and about/legal — one menu, each row opening its own screen.
///
/// Normally reached as a half-open draggable sheet from [MenuButton] (see
/// `embedded`/`scrollController`); `embedded: false` (the default) renders
/// it as a plain full-screen page instead, for anywhere else that still
/// wants to push straight to it.
class SettingsScreen extends ConsumerWidget {
  final bool embedded;
  final ScrollController? scrollController;

  const SettingsScreen({super.key, this.embedded = false, this.scrollController});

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
            // Flexible + scrollable: the language list keeps growing (6
            // languages fit the sheet without scrolling, but German as the
            // 7th pushed the last row past the screen edge and overflowed).
            // Wrapping it lets the sheet shrink to content when there's
            // room and scroll instead of overflowing once there isn't.
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: AppLanguage.values.map((l) {
                    final isSelected = l == lang;
                    return ListTile(
                      title: Text('${l.nativeName} (${l.englishName})'),
                      trailing: isSelected
                          ? Icon(Icons.check, color: Theme.of(ctx).colorScheme.primary)
                          : null,
                      onTap: () => Navigator.of(ctx).pop(l),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (selected != null) {
      ref.read(languageProvider.notifier).setLanguage(selected);
    }
  }

  /// Clears Flutter's in-memory image cache plus whatever the app has
  /// written to its OS temp directory (cached/downsampled images, anything
  /// a package writes there) — never app data or Hive boxes, those aren't
  /// "cache" and live elsewhere. Confirms first since this is destructive
  /// (cached images will simply be re-fetched/re-decoded next time they're
  /// needed, so nothing is actually lost — but the confirm still matters
  /// because the action is irreversible and the result isn't obvious).
  Future<void> _clearCache(BuildContext context, WidgetRef ref, AppLanguage lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'clearCacheTitle')),
        content: Text(S.t(lang, 'clearCacheConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'clearCacheTitle')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
      final dir = await getTemporaryDirectory();
      if (await dir.exists()) {
        await for (final entity in dir.list()) {
          try {
            await entity.delete(recursive: true);
          } catch (_) {
            // One stray locked/in-use file shouldn't stop the rest.
          }
        }
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(S.t(lang, 'clearCacheDone'))));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(S.t(lang, 'genericErrorTryAgain'))));
      }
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
    final beadSkin = ref.watch(beadSkinProvider);
    final premiumUnlocked = ref.watch(premiumUnlockedProvider);
    final stats = ref.watch(badgeStatsProvider);
    final earnedAsync = ref.watch(earnedBadgesProvider);
    final earnedCount = earnedAsync.asData?.value.length ?? 0;
    final favoriteCount = ref.watch(favoritesProvider).length;
    final friendCount = ref.watch(friendUidsProvider).asData?.value.length ?? 0;
    final isGuest = ref.watch(isGuestProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.asData?.value;
    final displayName = profile?.displayName?.isNotEmpty == true
        ? profile!.displayName!
        : (profile?.email ?? S.t(lang, 'guest'));
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // No background override here: this inherits the same
      // scaffoldBackgroundColor every other screen uses (the pale sageTint
      // in light mode, charcoalNavy in dark mode) so the hamburger-menu
      // panel and the full-page route both match the rest of the app
      // instead of having their own one-off background.
      appBar: embedded ? null : AppBar(title: Text(S.t(lang, 'settings'))),
      body: Column(
        children: [
          if (embedded) ...[
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withAlpha(140)
                      : AppTheme.charcoalNavy.withAlpha(64),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                S.t(lang, 'settings'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
          Expanded(
            child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, AppTheme.navBarClearance),
        children: [
          _SettingsCard(
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                minLeadingWidth: 0,
                leading: InitialsAvatar(name: displayName, radius: 26),
                title: Text(
                  displayName,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600, fontSize: 15.5),
                ),
                subtitle: Text(
                  S.t(lang, 'dayStreak', {'n': '${stats.currentStreak}'}),
                  style: const TextStyle(fontSize: 12.5),
                ),
                trailing: Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileEditScreen()),
                ),
              ),
              // Guest-only: the upgrade CTA now lives right under the
              // "Guest" name itself (it used to sit in its own card at the
              // very bottom of the whole menu), so it's seen immediately
              // rather than only after scrolling all the way down. Its own
              // distinct look (solid gold badge, bold label) rather than
              // the generic muted-tint _SettingsTile style — it's the one
              // row in this card meant to read as an upgrade prompt, not
              // just another menu item.
              if (isGuest) ...[
                const _SettingsDivider(),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: const BoxDecoration(
                            color: AppTheme.gold,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.person_add_alt_1_rounded,
                            size: 17,
                            color: AppTheme.charcoalNavy,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            S.t(lang, 'createAccountButton'),
                            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: scheme.onSurfaceVariant, size: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'supportSection')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.favorite_rounded,
                color: Colors.redAccent,
                title: S.t(lang, 'supportScreenTitle'),
                trailingText: premiumUnlocked ? S.t(lang, 'supportUnlockedTrailing') : null,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SupportScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.cloud_sync_outlined,
                color: Colors.teal,
                title: S.t(lang, 'backupScreenTitle'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BackupScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Activity now leads (ahead of Preferences): it's where the
          // premium-gated features live (bead skins, social/friends), so
          // it belongs higher up than plain toggles like dark mode/sound.
          // Order within the card is deliberate too — premium-adjacent
          // items (bead skins, friends) first, then stats/favorites,
          // then goals/reminders, badges last.
          _SectionLabel(S.t(lang, 'activitySection')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.auto_awesome_mosaic_rounded,
                color: Colors.brown,
                title: S.t(lang, 'beadSkinTitle'),
                trailingText: S.t(lang, beadSkin.labelKey),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BeadSkinScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.groups_rounded,
                color: Colors.purple,
                title: S.t(lang, 'friends'),
                trailingText: '$friendCount',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SocialScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.bar_chart_rounded,
                color: Colors.blue,
                title: S.t(lang, 'statsTitle'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const StatsScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.star_rounded,
                color: Colors.pink,
                title: S.t(lang, 'favorites'),
                trailingText: '$favoriteCount',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.flag_rounded,
                color: Colors.green,
                title: S.t(lang, 'myGoals'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const GoalsScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.notifications_active_rounded,
                color: Colors.orange,
                title: S.t(lang, 'reminders'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const RemindersScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.schedule_rounded,
                color: Colors.teal,
                title: S.t(lang, 'prayerTimesTitle'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrayerSettingsScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.military_tech_rounded,
                color: AppTheme.gold,
                title: S.t(lang, 'badges'),
                trailingText: '$earnedCount/${allBadges.length}',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const BadgesScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'preferences')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.language,
                color: Colors.blue,
                title: S.t(lang, 'language'),
                trailingText: lang.nativeName,
                onTap: () => _showLanguagePicker(context, ref, lang),
              ),
              const _SettingsDivider(),
              _SettingsSwitchTile(
                icon: themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                color: Colors.indigo,
                title: S.t(lang, 'darkMode'),
                value: themeMode == ThemeMode.dark,
                onChanged: (value) => ref
                    .read(appThemeModeProvider.notifier)
                    .setThemeMode(value ? ThemeMode.dark : ThemeMode.light),
              ),
              const _SettingsDivider(),
              _SettingsSwitchTile(
                icon: Icons.volume_up,
                color: Colors.teal,
                title: S.t(lang, 'soundEffects'),
                value: soundEnabled,
                onChanged: (value) => ref.read(soundEnabledProvider.notifier).setEnabled(value),
              ),
              const _SettingsDivider(),
              _SettingsSwitchTile(
                icon: Icons.vibration,
                color: Colors.deepOrange,
                title: S.t(lang, 'hapticFeedback'),
                value: hapticEnabled,
                onChanged: (value) => ref.read(hapticEnabledProvider.notifier).setEnabled(value),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'aboutSection')),
          _SettingsCard(
            children: [
              _SettingsTile(
                icon: Icons.info_rounded,
                color: Colors.blueGrey,
                title: S.t(lang, 'aboutApp'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AboutScreen()),
                ),
              ),
              const _SettingsDivider(),
              _SettingsTile(
                icon: Icons.cleaning_services_rounded,
                color: Colors.cyan,
                title: S.t(lang, 'clearCacheTitle'),
                onTap: () => _clearCache(context, ref, lang),
              ),
            ],
          ),
          const SizedBox(height: 28),
          // Logged-in only: guests have nothing to log out of or delete —
          // their upgrade option now sits at the top, under their name.
          if (!isGuest)
            _SettingsCard(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const _IconBadge(icon: Icons.logout_rounded, color: Colors.redAccent),
                  title: Text(
                    S.t(lang, 'logout'),
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
                  ),
                  onTap: () => _confirmLogout(context, ref, lang),
                ),
                const _SettingsDivider(),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const _IconBadge(icon: Icons.delete_forever_rounded, color: Colors.redAccent),
                  title: Text(
                    S.t(lang, 'deleteAccountTitle'),
                    style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(S.t(lang, 'deleteAccountRowSubtitle')),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const DeleteAccountScreen()),
                  ),
                ),
              ],
            ),
          const SizedBox(height: 16),
            ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Consistent rounded card shell used for every settings group — flat
/// (no shadow), a soft fill color and generous corner radius so grouped
/// rows read as one unified block instead of a plain list.
class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    // A plain Container+BoxDecoration paints the fill color *above* the
    // ListTile's own Material ancestor, which swallows the tap ink splash
    // and the ListTile's own background. Using Material here instead makes
    // this the nearest Material ancestor, so splashes render correctly.
    // Same card-on-page formula as every other screen: white in light
    // mode, navy in dark mode — so this group of rows reads as the same
    // kind of card as a dhikr or 99-Names card.
    return Material(
      color: AppTheme.cardColor(context),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}

/// A divider inset to align with the row titles (past the icon badge),
/// rather than running edge-to-edge under the icon.
class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      indent: 60,
      color: Theme.of(context).colorScheme.outlineVariant.withAlpha(102),
    );
  }
}

/// Small rounded-square icon badge (iOS Settings-style) that gives each row
/// a distinct accent color instead of a flat monochrome icon.
class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withAlpha(41),
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 18, color: color),
    );
  }
}

/// A navigation row: colored icon badge, title, and either a trailing value
/// + chevron or just a chevron.
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String? trailingText;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // A plain ListTile hands its `title` an Expanded slot and its `trailing`
    // slot whatever width it asks for *first* -- so a long trailingText (a
    // mosque bead-skin's name, say) could still claim more room than the
    // row actually had left over, squeezing "Beads" itself down until it
    // wrapped onto two lines.
    //
    // A first rewrite gave the title a flat pixel cap instead, reasoning
    // that it was always "the short one" -- but on a narrow device, this
    // screen's one genuinely long static title ("Upgrade to Premium") can
    // sit right at the edge of the row's *actual* available width, which a
    // guessed pixel number can't know. With no trailingText to share the
    // squeeze, nothing was flexible, and the row overflowed instead.
    //
    // The actual fix: let Row's own flex math compute the split, which
    // always sums to the real available width, never a guess. The title
    // and the trailing pill share one Expanded slot (so the badge and
    // chevron's fixed width is correctly subtracted first), each wrapped
    // in Flexible so either can ellipsize rather than overflow, and
    // spaceBetween pins title to that slot's left edge and the pill to its
    // right (flush before the chevron) using their real rendered sizes --
    // so in the overwhelmingly common case, where both fit, they simply
    // show in full with the natural gap between; the title's higher flex
    // share means it's the pill that gives way first if space ever is
    // tight enough for one of them to actually shrink.
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            _IconBadge(icon: icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    flex: 3,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14.5),
                    ),
                  ),
                  if (trailingText != null)
                    Flexible(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        // A soft pill tinted with this row's own icon color,
                        // not just bare text -- a current value reads as a
                        // small status/tag rather than an afterthought, and
                        // the tint ties it back to the icon badge beside it.
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withAlpha(28),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            trailingText!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                                color: color, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant, size: 20),
          ],
        ),
      ),
    );
  }
}

/// A toggle row with the same colored icon badge as [_SettingsTile], for
/// visual consistency between navigation rows and switches.
class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: _IconBadge(icon: icon, color: color),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14.5)),
      // Switch only: the row itself has no onTap, so only tapping the
      // AppSwitch toggles the setting.
      trailing: AppSwitch(value: value, onChanged: onChanged),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              letterSpacing: 0.6,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
