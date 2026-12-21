import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import 'auth/login_screen.dart';
import 'support_screen.dart';

/// Manual cloud backup/restore of everything DhikrRepository keeps locally
/// (counts, streaks, custom dhikrs, favorites, bead skin choice, reminders,
/// per-dhikr targets, prayer tracking) — a Support-unlocked perk, reached
/// from Settings.
///
/// Deliberately a snapshot, not continuous sync: "Back up now" uploads
/// everything as it stands; "Restore from backup" replaces everything on
/// this device with the last upload. No merging between two devices' data
/// — simple and predictable, at the cost of not handling "I used two
/// phones this week" gracefully. Needs both premium *and* being signed in
/// (a guest account has no cloud place to keep a backup).
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  bool _busy = false;
  Future<DateTime?>? _lastBackupFuture;

  @override
  void initState() {
    super.initState();
    _refreshLastBackup();
  }

  void _refreshLastBackup() {
    final uid = ref.read(currentUidProvider);
    _lastBackupFuture =
        uid == null ? null : ref.read(firestoreRepositoryProvider).localBackupUpdatedAt(uid);
  }

  void _showSnack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _backupNow(AppLanguage lang, String uid) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final data = ref.read(dhikrRepositoryProvider).exportAllDataForBackup();
      await ref.read(firestoreRepositoryProvider).uploadLocalBackup(uid, data);
      _showSnack(S.t(lang, 'backupSuccessMessage'));
      setState(_refreshLastBackup);
    } catch (_) {
      _showSnack(S.t(lang, 'genericErrorTryAgain'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore(AppLanguage lang, String uid) async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'backupConfirmRestoreTitle')),
        content: Text(S.t(lang, 'backupConfirmRestoreBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'backupRestoreButton')),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final data = await ref.read(firestoreRepositoryProvider).downloadLocalBackup(uid);
      if (data == null) {
        _showSnack(S.t(lang, 'backupNoBackupToRestore'));
        return;
      }
      await ref.read(dhikrRepositoryProvider).restoreAllDataFromBackup(data);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(S.t(lang, 'backupRestoreDoneTitle')),
          content: Text(S.t(lang, 'backupRestoreDoneBody')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(S.t(lang, 'backupRestoreDoneButton')),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) _showSnack(S.t(lang, 'genericErrorTryAgain'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isPremium = ref.watch(premiumUnlockedProvider);
    final uid = ref.watch(currentUidProvider);

    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'backupScreenTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        children: [
          Icon(Icons.cloud_sync_outlined, size: 56, color: AppTheme.navy),
          const SizedBox(height: 16),
          Text(
            S.t(lang, 'backupHeadline'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            S.t(lang, 'backupDescription'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 28),
          if (!isPremium)
            _LockedNotice(
              text: S.t(lang, 'backupLockedMessage'),
              buttonText: S.t(lang, 'supportScreenTitle'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupportScreen()),
              ),
            )
          else if (uid == null)
            _LockedNotice(
              text: S.t(lang, 'backupSignInRequiredMessage'),
              buttonText: S.t(lang, 'backupSignInButton'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
            )
          else ...[
            FutureBuilder<DateTime?>(
              future: _lastBackupFuture,
              builder: (context, snapshot) {
                final date = snapshot.data;
                return Text(
                  date == null
                      ? S.t(lang, 'backupNeverBackedUp')
                      : S.t(lang, 'backupLastBackup', {'date': DateFormat.yMMMd().add_Hm().format(date)}),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                );
              },
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _busy ? null : () => _backupNow(lang, uid),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.navy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size.fromHeight(50),
              ),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                    )
                  : const Icon(Icons.cloud_upload_outlined, size: 20),
              label: Text(S.t(lang, 'backupNowButton')),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _restore(lang, uid),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                minimumSize: const Size.fromHeight(50),
                side: const BorderSide(color: AppTheme.navy),
              ),
              icon: const Icon(Icons.cloud_download_outlined, size: 20, color: AppTheme.navy),
              label: Text(
                S.t(lang, 'backupRestoreButton'),
                style: const TextStyle(color: AppTheme.navy, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LockedNotice extends StatelessWidget {
  final String text;
  final String buttonText;
  final VoidCallback onPressed;

  const _LockedNotice({required this.text, required this.buttonText, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(Icons.lock_outline, size: 28, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(height: 10),
        Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
          child: Text(buttonText),
        ),
      ],
    );
  }
}
