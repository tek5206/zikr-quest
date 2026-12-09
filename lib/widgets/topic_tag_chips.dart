import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../models/dhikr_topic.dart';
import '../theme/app_theme.dart';

/// Small, non-interactive tag chips shown under a dhikr/Name card — up to
/// [maxTags] of its [DhikrTopic]s (e.g. "Huzur", "Şükür").
class TopicTagChips extends StatelessWidget {
  final List<DhikrTopic> topics;
  final AppLanguage lang;
  final int maxTags;

  const TopicTagChips({
    super.key,
    required this.topics,
    required this.lang,
    this.maxTags = 2,
  });

  @override
  Widget build(BuildContext context) {
    if (topics.isEmpty) return const SizedBox.shrink();
    final shown = topics.take(maxTags);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final topic in shown)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.navy.withAlpha(20),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              topic.localizedLabel(lang),
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.navy,
              ),
            ),
          ),
      ],
    );
  }
}
