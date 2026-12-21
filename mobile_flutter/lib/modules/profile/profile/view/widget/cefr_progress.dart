import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/top_bar/cefr_badge.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';
import 'package:lingua_play/modules/profile/profile/view/widget/cefr_chart_painter.dart';

/// Level over time, from the placement and weekly tests.
class CefrProgress extends StatelessWidget {
  const CefrProgress({super.key});

  @override
  Widget build(BuildContext context) {
    final points = context.select((ProfileBloc b) => b.state.levelPoints);
    final scheme = Theme.of(context).colorScheme;
    if (points.isEmpty) {
      return Card(
        child: ListTile(
          leading: Icon(AppIcons.chartLineUp, color: scheme.primary),
          title: Text(AppStrings.profileNoResults.trans),
          subtitle: Text(AppStrings.profileNoResultsBody.trans),
          trailing: Icon(Directionality.of(context) == TextDirection.rtl
              ? AppIcons.caretLeft
              : AppIcons.caretRight),
          onTap: () => RouterHandler.navigate(context, AppRouterKeys.assessment,
              extra: TestKind.placement),
        ),
      );
    }
    final first = points.first;
    final last = points.last;
    final note = points.length < 2
        ? AppStrings.profileFirstResult.trans
        : last.score > first.score
            ? AppStrings.profileWentUp
                .transNamed({'from': first.level, 'to': last.level})
            : AppStrings.profileSteady.transNamed({'level': last.level});
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              CefrBadge(last.level),
              const SizedBox(width: 10),
              Expanded(
                child: Text(note,
                    style: TextStyle(color: scheme.onSurfaceVariant)),
              ),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: Semantics(
                label: AppStrings.profileChartLabel
                    .transNamed({'from': first.level, 'to': last.level}),
                child: CustomPaint(
                  painter: CefrChartPainter(
                    points: [for (final p in points) p.score],
                    lp: Lp.of(context),
                    line: scheme.primary,
                    grid: scheme.outlineVariant,
                    label: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
