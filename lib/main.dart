import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/dhikr_repository.dart';
import 'firebase_options.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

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
}
