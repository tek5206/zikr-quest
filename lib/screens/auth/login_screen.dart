import 'dart:async';
import 'dart:io' show Platform;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/strings.dart';
import '../../services/analytics_service.dart';
import '../../state/auth_providers.dart';
import '../../state/locale_provider.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/ltr_app_bar.dart';

/// Account screen — reached only from Settings, never shown as a wall on
/// app start (see AuthGate). Two modes:
///  * Create (default): links the current guest session to a real account,
///    keeping every bit of local/cloud progress under the same uid.
///  * Sign in: for someone who already has an account (e.g. on another
///    device) and wants to switch into it on this device instead.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _signInMode = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, {String? analyticsMethod}) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      await action();
      if (analyticsMethod != null) {
        if (_signInMode) {
          unawaited(AnalyticsService.signIn(analyticsMethod));
        } else {
          unawaited(AnalyticsService.signUp(analyticsMethod));
        }
      }
      if (mounted) Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? e.code);
    } catch (e) {
      _showError('$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitEmailForm() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = ref.read(authRepositoryProvider);
    final email = _emailCtrl.text.trim();
    final password = _passwordCtrl.text;
    await _run(
      () => _signInMode
          ? repo.signInWithEmail(email: email, password: password)
          : repo.upgradeWithEmail(email: email, password: password),
      analyticsMethod: 'password',
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final repo = ref.read(authRepositoryProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        title: Text(_signInMode ? S.t(lang, 'signInTitle') : S.t(lang, 'createAccountTitle')),
      )),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: AppLogo(size: 72)),
                  const SizedBox(height: 8),
                  Text(
                    // Sign-in keeps its own heading, but the create-account
                    // screen shows the app's name here instead of a generic
                    // "Create your account" — the app bar above still says
                    // that, this is just the big welcoming heading under
                    // the logo.
                    _signInMode ? S.t(lang, 'signInTitle') : S.t(lang, 'appTitle'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  if (!_signInMode) ...[
                    const SizedBox(height: 8),
                    Text(
                      S.t(lang, 'createAccountSubtitle'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: S.t(lang, 'emailLabel')),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? S.t(lang, 'enterValidEmailError') : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordCtrl,
                    obscureText: true,
                    decoration: InputDecoration(labelText: S.t(lang, 'passwordLabel')),
                    validator: (v) =>
                        (v == null || v.length < 6) ? S.t(lang, 'passwordMinLengthError') : null,
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _loading ? null : _submitEmailForm,
                    child: Text(_signInMode ? S.t(lang, 'signInTitle') : S.t(lang, 'createAccountButton')),
                  ),
                  TextButton(
                    onPressed: _loading ? null : () => setState(() => _signInMode = !_signInMode),
                    child: Text(_signInMode
                        ? S.t(lang, 'newHereCreateAccount')
                        : S.t(lang, 'alreadyHaveAccountSignIn')),
                  ),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(S.t(lang, 'orDivider')),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _loading
                        ? null
                        : () => _run(
                              () async {
                                if (_signInMode) {
                                  await repo.signInWithGoogle();
                                } else {
                                  await repo.upgradeWithGoogle();
                                }
                              },
                              analyticsMethod: 'google.com',
                            ),
                    icon: const Icon(Icons.g_mobiledata, size: 28),
                    label: Text(S.t(lang, 'continueWithGoogle')),
                  ),
                  if (Platform.isIOS || Platform.isMacOS) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loading
                          ? null
                          : () => _run(
                                () => _signInMode
                                    ? repo.signInWithApple()
                                    : repo.upgradeWithApple(),
                                analyticsMethod: 'apple.com',
                              ),
                      icon: const Icon(Icons.apple),
                      label: Text(S.t(lang, 'continueWithApple')),
                    ),
                  ],
                  if (_loading) ...[
                    const SizedBox(height: 20),
                    const Center(child: CircularProgressIndicator()),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
