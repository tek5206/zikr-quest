import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/dhikr_repository.dart';
import 'firebase_options.dart';
import 'state/providers.dart';

Future<void> main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

    // Crash reporting: every uncaught Flutter-framework error and every
    // uncaught error elsewhere in the Dart zone is sent to Crashlytics —
    // anonymous (tied to Firebase's own install id, never to a name or
    // email) and only in release/profile builds, so a crash hit while
    // debugging locally doesn't pollute the dashboard.
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(!kDebugMode);

    final repository = DhikrRepository();
    await repository.init();

    runApp(
      ProviderScope(
        overrides: [
          dhikrRepositoryProvider.overrideWithValue(repository),
        ],
        child: const ZikrQuestApp(),
      ),
    );
  }, (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
  });
}
