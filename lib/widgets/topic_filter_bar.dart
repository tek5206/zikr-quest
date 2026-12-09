import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/dhikr_topic.dart';
import '../theme/app_theme.dart';

/// The "Ne için?" horizontal row of filter chips shown above a dhikr/Name
/// list — one chip per [DhikrTopic], plus an "All" chip that clears the
/// filter. Single-select: tapping the already-selected chip clears it.
class TopicFilterBar extends StatelessWidget {
  final DhikrTopic? selected;
  final ValueChanged<DhikrTopic?> onChanged;
  final AppLanguage lang;

  const TopicFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final unselectedColor = isDark ? Colors.white : AppTheme.charcoalNavy;
    final unselectedBg = isDark ? AppTheme.charcoalNavy : Colors.white;
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: DhikrTopic.values.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            final isSelected = selected == null;
            return ChoiceChip(
              label: Text(S.t(lang, 'allTopics')),
              selected: isSelected,
              onSelected: (_) => onChanged(null),
              selectedColor: AppTheme.navy,
              backgroundColor: unselectedBg,
              side: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : unselectedColor,
                fontWeight: FontWeight.w600,
              ),
            );
          }
          final topic = DhikrTopic.values[index - 1];
          final isSelected = selected == topic;
          return ChoiceChip(
            avatar: Icon(
              topic.icon,
              size: 16,
              color: isSelected ? Colors.white : (isDark ? AppTheme.gold : AppTheme.navy),
            ),
            label: Text(topic.localizedLabel(lang)),
            selected: isSelected,
            onSelected: (_) => onChanged(isSelected ? null : topic),
            selectedColor: AppTheme.navy,
            backgroundColor: unselectedBg,
            side: BorderSide(color: isDark ? Colors.white24 : Colors.black12),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : unselectedColor,
              fontWeight: FontWeight.w600,
            ),
          );
        },
      ),
    );
  }
}
