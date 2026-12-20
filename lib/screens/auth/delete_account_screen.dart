import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_language.dart';
import '../../l10n/strings.dart';
import '../../services/analytics_service.dart';
import '../../state/auth_providers.dart';
import '../../state/locale_provider.dart';
import '../../state/profile_providers.dart';
import '../../widgets/ltr_app_bar.dart';

/// Lets a signed-in user permanently delete their account: cloud data first
/// (FirestoreRepository.deleteAllUserData), then the Firebase Auth account
/// itself (AuthRepository.deleteAccount). Reachable from Settings, only
/// when signed in with a real account — a guest session has no account to
/// delete, and shows [_GuestNotice] instead if somehow opened anyway.
///
/// After a successful delete, `authStateChanges` emits null and `AuthGate`
/// (the app's root) reacts to that exactly as it does after a sign-out: it
/// silently opens a fresh anonymous guest session and rebuilds MainShell.
/// This screen only needs to pop itself off, back to that root.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  bool _deleting = false;
  String? _errorKey;

  Future<void> _confirmAndDelete(AppLanguage lang) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'deleteAccountConfirmTitle')),
        content: Text(S.t(lang, 'deleteAccountConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'deleteAccountButton')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _delete(lang);
  }

  Future<void> _delete(AppLanguage lang) async {
    final uid = ref.read(currentUidProvider);
    if (uid == null) return;

    setState(() {
      _deleting = true;
      _errorKey = null;
    });

    try {
      // Cloud data first, while the auth token is still valid to write it —
      // if this succeeds but the auth delete below fails (e.g. needs
      // re-auth), the user just ends up with a clean cloud slate under an
      // account they can still sign back into and delete again.
      await ref.read(firestoreRepositoryProvider).deleteAllUserData(uid);
      await ref.read(authRepositoryProvider).deleteAccount();
      unawaited(AnalyticsService.accountDeleted());
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _errorKey = e.code == 'requires-recent-login'
            ? 'deleteAccountReauthRequired'
            : 'deleteAccountError';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _errorKey = 'deleteAccountError';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isGuest = ref.watch(isGuestProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'deleteAccountTitle')))),
      body: isGuest ? _GuestNotice(lang: lang) : _buildAccountContent(lang),
    );
  }

  Widget _buildAccountContent(AppLanguage lang) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          S.t(lang, 'deleteAccountIntro'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        _Bullet(S.t(lang, 'deleteAccountBulletCloud')),
        _Bullet(S.t(lang, 'deleteAccountBulletFriends')),
        _Bullet(S.t(lang, 'deleteAccountBulletSignin')),
        const SizedBox(height: 16),
        Text(
          S.t(lang, 'deleteAccountKeepsLocalNote'),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        if (_errorKey != null) ...[
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.redAccent.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              S.t(lang, _errorKey!),
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
        const SizedBox(height: 28),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.redAccent,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: _deleting ? null : () => _confirmAndDelete(lang),
          child: _deleting
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Text(S.t(lang, 'deleteAccountDeleting')),
                  ],
                )
              : Text(S.t(lang, 'deleteAccountButton')),
        ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;
  const _Bullet(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2, right: 10),
            child: Icon(Icons.remove_circle_outline, size: 18, color: Colors.redAccent),
          ),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _GuestNotice extends StatelessWidget {
  final AppLanguage lang;
  const _GuestNotice({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Text(
        S.t(lang, 'deleteAccountGuestNotice'),
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
