import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/test_kit/grade_view.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/tests/practice/controller/practice_bloc.dart';

/// Score or AI verdict, advice, and another test (same level, or the level
/// above/below when this one was too easy/hard).
class PracticeSummary extends StatelessWidget {
  const PracticeSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<PracticeBloc>();
    final s = bloc.state;
    final scheme = Theme.of(context).colorScheme;
    final level = bloc.args.level;
    final idx = cefrIndex(level);
    final g = s.grade;
    String advice;
    String? suggest;
    if (g != null) {
      final diff = cefrIndex(g.level) - idx;
      final args = {'level': level, 'got': g.level};
      advice = diff > 0
          ? AppStrings.testsAdvAbove.transNamed(args)
          : diff < 0
              ? AppStrings.testsAdvBelow.transNamed(args)
              : AppStrings.testsAdvOn.transNamed(args);
    } else if (s.ratio >= 0.85) {
      advice = AppStrings.testsAdvEasy.trans;
      if (idx < cefrLevels.length - 1) suggest = cefrLevels[idx + 1];
    } else if (s.ratio >= 0.6) {
      advice = AppStrings.testsAdvGood.trans;
    } else {
      advice = AppStrings.testsAdvHard.trans;
      if (idx > 0) suggest = cefrLevels[idx - 1];
    }
    void again(String lvl) =>
        RouterHandler.navigate(context, AppRouterKeys.practice,
            routerType: RouterType.pushReplacementNamed,
            extra: PracticeArgs(bloc.args.style, lvl));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 8),
      Center(child: Icon(bloc.skill.icon, size: 56, color: bloc.skill.color)),
      const SizedBox(height: 12),
      if (g == null)
        Center(
          child: Text('${s.correct} / ${s.total}',
              textDirection: TextDirection.ltr,
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
        ),
      const SizedBox(height: 8),
      Text(advice,
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 16)),
      const SizedBox(height: 16),
      if (g != null) GradeView(grade: g),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => again(level),
        icon: const Icon(AppIcons.arrowClockwise),
        label: Text(AppStrings.testsAgainSame.trans),
      ),
      if (suggest != null) ...[
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => again(suggest!),
          child: Text(AppStrings.testsTryLevel.transNamed({'level': suggest})),
        ),
      ],
      TextButton(
          onPressed: () => RouterHandler.pop(context),
          child: Text(AppStrings.back.trans)),
    ]);
  }
}
