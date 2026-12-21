import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';

/// "What is it recited for?" categories — the same tag shown as a chip on
/// each dhikr/Name card, and used to filter the dhikr and 99-Names lists.
/// Derived from each dhikr's/Name's own traditional meaning and intention,
/// never invented per-item.
enum DhikrTopic {
  /// Not a traditional category — the fallback tag for any dhikr with no
  /// hand-authored topic in `dhikr_topics.dart`'s map, which in practice
  /// means a user-created one (see `DhikrRepository.addCustomDhikr`'s
  /// `custom_` id prefix). Lets a custom dhikr still surface under one
  /// "Ne için?" filter chip instead of only ever showing up in "All".
  custom,
  healing,
  provision,
  hardship,
  forgiveness,
  protection,
  peace,
  knowledge,
  familyLove,
  gratitude,
  guidance,
  patience,
  duaAcceptance,
  repentance,
  mercy,
  strength,
  honor,
  success,
}

extension DhikrTopicLabel on DhikrTopic {
  String get _key {
    switch (this) {
      case DhikrTopic.custom:
        return 'topic_custom';
      case DhikrTopic.healing:
        return 'topic_healing';
      case DhikrTopic.provision:
        return 'topic_provision';
      case DhikrTopic.hardship:
        return 'topic_hardship';
      case DhikrTopic.forgiveness:
        return 'topic_forgiveness';
      case DhikrTopic.protection:
        return 'topic_protection';
      case DhikrTopic.peace:
        return 'topic_peace';
      case DhikrTopic.knowledge:
        return 'topic_knowledge';
      case DhikrTopic.familyLove:
        return 'topic_familyLove';
      case DhikrTopic.gratitude:
        return 'topic_gratitude';
      case DhikrTopic.guidance:
        return 'topic_guidance';
      case DhikrTopic.patience:
        return 'topic_patience';
      case DhikrTopic.duaAcceptance:
        return 'topic_duaAcceptance';
      case DhikrTopic.repentance:
        return 'topic_repentance';
      case DhikrTopic.mercy:
        return 'topic_mercy';
      case DhikrTopic.strength:
        return 'topic_strength';
      case DhikrTopic.honor:
        return 'topic_honor';
      case DhikrTopic.success:
        return 'topic_success';
    }
  }

  /// Localized label for the current UI language.
  String localizedLabel(AppLanguage lang) => S.t(lang, _key);

  /// A small representative icon for the chip.
  IconData get icon {
    switch (this) {
      case DhikrTopic.custom:
        return Icons.edit_note_outlined;
      case DhikrTopic.healing:
        return Icons.healing_outlined;
      case DhikrTopic.provision:
        return Icons.eco_outlined;
      case DhikrTopic.hardship:
        return Icons.cloud_outlined;
      case DhikrTopic.forgiveness:
        return Icons.favorite_border;
      case DhikrTopic.protection:
        return Icons.shield_outlined;
      case DhikrTopic.peace:
        return Icons.spa_outlined;
      case DhikrTopic.knowledge:
        return Icons.menu_book_outlined;
      case DhikrTopic.familyLove:
        return Icons.family_restroom_outlined;
      case DhikrTopic.gratitude:
        return Icons.volunteer_activism_outlined;
      case DhikrTopic.guidance:
        return Icons.explore_outlined;
      case DhikrTopic.patience:
        return Icons.hourglass_empty;
      case DhikrTopic.duaAcceptance:
        return Icons.front_hand_outlined;
      case DhikrTopic.repentance:
        return Icons.refresh;
      case DhikrTopic.mercy:
        return Icons.favorite_outlined;
      case DhikrTopic.strength:
        return Icons.fitness_center_outlined;
      case DhikrTopic.honor:
        return Icons.military_tech_outlined;
      case DhikrTopic.success:
        return Icons.auto_awesome_outlined;
    }
  }
}
