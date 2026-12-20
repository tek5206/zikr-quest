import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';

/// Lets the signed-in user edit their own display name. Email is shown but
/// not editable here (changing it needs re-authentication).
class ProfileEditScreen extends ConsumerStatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  ConsumerState<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends ConsumerState<ProfileEditScreen> {
  final _nameCtrl = TextEditingController();
  bool _initialized = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save(AppLanguage lang) async {
    final uid = ref.read(currentUidProvider);
    final name = _nameCtrl.text.trim();
    if (uid == null || name.isEmpty) return;
    setState(() => _saving = true);
    await ref.read(firestoreRepositoryProvider).updateProfile(uid, displayName: name);
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.t(lang, 'profileSaved'))),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final profile = profileAsync.asData?.value;

    if (!_initialized && profile != null) {
      _nameCtrl.text = profile.displayName ?? '';
      _initialized = true;
    }

    final initial = (profile?.displayName?.isNotEmpty == true
            ? profile!.displayName!
            : profile?.email ?? '?')
        .substring(0, 1)
        .toUpperCase();

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'editProfile')))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppTheme.navy,
              child: Text(
                initial,
                style: const TextStyle(fontSize: 30, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(S.t(lang, 'displayName'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: InputDecoration(
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              hintText: S.t(lang, 'displayNameHint'),
            ),
          ),
          const SizedBox(height: 20),
          Text(S.t(lang, 'emailLabel'), style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(120),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(profile?.email ?? S.t(lang, 'guest')),
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _saving ? null : () => _save(lang),
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : Text(S.t(lang, 'save')),
          ),
        ],
      ),
    );
  }
}
