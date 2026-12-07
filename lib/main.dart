import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/dhikr_repository.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
