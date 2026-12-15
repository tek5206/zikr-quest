// Widget-level smoke test for TopicTagChips (lib/widgets/topic_tag_chips.dart).
//
// This file previously held the default `flutter create` counter-app test
// (it imported a non-existent `MyApp` from main.dart and a package,
// `material_ui`, that isn't even a dependency — it never compiled). The app
// itself is `ZikrQuestApp` (lib/app.dart), but pumping the whole app needs
// Firebase + Hive native plugins that aren't available under `flutter test`,
// so this test instead exercises a small, dependency-free widget directly —
// real coverage, without needing to fake the whole platform.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zikr_quest/l10n/app_language.dart';
import 'package:zikr_quest/l10n/strings.dart';
import 'package:zikr_quest/models/dhikr_topic.dart';
import 'package:zikr_quest/widgets/topic_tag_chips.dart';

void main() {
  testWidgets('TopicTagChips renders nothing for an empty topic list',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TopicTagChips(topics: [], lang: AppLanguage.en),
        ),
      ),
    );

    // The non-empty branch is the only place a Wrap is built.
    expect(find.byType(Wrap), findsNothing);
  });

  testWidgets('TopicTagChips shows a chip per topic, up to maxTags',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TopicTagChips(
            topics: [DhikrTopic.healing, DhikrTopic.peace, DhikrTopic.mercy],
            lang: AppLanguage.en,
            maxTags: 2,
          ),
        ),
      ),
    );

    expect(find.byType(Wrap), findsOneWidget);
    expect(find.text(S.t(AppLanguage.en, 'topic_healing')), findsOneWidget);
    expect(find.text(S.t(AppLanguage.en, 'topic_peace')), findsOneWidget);
    // The third topic is cut off by maxTags: 2.
    expect(find.text(S.t(AppLanguage.en, 'topic_mercy')), findsNothing);
  });
}
