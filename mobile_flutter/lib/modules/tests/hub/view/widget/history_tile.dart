import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/test_kit/level_badge.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/core/repository/models/models.dart';

/// One past test: what it was, when, the score and the level.
class HistoryTile extends StatelessWidget {
  const HistoryTile({super.key, required this.record});
  final TestRecord record;

  @override
  Widget build(BuildContext context) {
    final skill = record.skill == null ? null : Skill.fromName(record.skill);
    final style = skill == null
        ? null
        : examStyles
            .where((s) => s.skill == skill && s.id == record.style)
            .firstOrNull;
    final title = switch (record.kind) {
      'placement' => AppStrings.testsPlacement.trans,
      'weekly' => AppStrings.testsWeekly.trans,
      _ => [
          if (skill != null) skill.labelKey.trans,
          if (style != null) style.titleKey.trans,
        ].join(' · '),
    };
    final d = record.createdAt;
    final details = record.details;
    final total = details['total'];
    final sub = [
      '${d.day}/${d.month}/${d.year}',
      if (record.kind == 'practice' && total is num && total > 0)
        AppStrings.testsCorrectCount.transNamed(
            {'correct': '${details['correct']}', 'total': '$total'}),
    ].join('  ·  ');
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        dense: true,
        leading: Icon(skill?.icon ?? AppIcons.sealCheckFill,
            color: skill?.color ?? Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(sub),
        trailing: record.level == null
            ? null
            : LevelBadge(
                // Writing/speaking practice: the level the AI saw; others:
                // the level practised.
                level: details['grade'] != null
                    ? cefrFromScore(record.score ?? 0)
                    : record.level!,
                size: 34),
      ),
    );
  }
}
