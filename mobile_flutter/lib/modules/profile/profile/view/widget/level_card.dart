import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/components/test_kit/level_badge.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// The saved level, progress to the next one and the weekly test; or an
/// invitation to the placement test.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    final (info, weeklyIn) =
        context.select((ProfileBloc b) => (b.state.myLevel, b.state.weeklyIn));
    final scheme = Theme.of(context).colorScheme;
    void open(TestKind k) =>
        RouterHandler.navigate(context, AppRouterKeys.assessment, extra: k);

    if (info == null) {
      return Card(
        color: scheme.primaryContainer,
        child: ListTile(
          leading: const Icon(AppIcons.target),
          title: Text(AppStrings.profileFindLevel.trans,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(AppStrings.testsPlacementSub.trans),
          trailing: Icon(Directionality.of(context) == TextDirection.rtl
              ? AppIcons.caretLeft
              : AppIcons.caretRight),
          onTap: () => open(TestKind.placement),
        ),
      );
    }

    final idx = cefrIndex(info.level);
    final next = idx < cefrLevels.length - 1 ? cefrLevels[idx + 1] : null;
    final progress = (info.score - info.score.floor()).clamp(0.0, 1.0);
    final due = weeklyIn != null && weeklyIn <= 0;
    final muted = TextStyle(color: scheme.onSurfaceVariant, fontSize: 13);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              LevelBadge(level: info.level, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                        AppStrings.profileYourLevel
                            .transNamed({'level': info.level}),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 6),
                    if (next != null) ...[
                      LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      const SizedBox(height: 4),
                      Text(
                          AppStrings.profileToNext.transNamed({
                            'pct': '${(progress * 100).round()}',
                            'level': next,
                          }),
                          style: muted),
                    ] else
                      Text(AppStrings.profileTopLevel.trans, style: muted),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 12),
            if (due)
              FilledButton.icon(
                onPressed: () => open(TestKind.weekly),
                icon: const Icon(AppIcons.calendarCheck),
                label: Text(AppStrings.profileWeeklyReady.trans),
              )
            else
              Row(children: [
                Icon(AppIcons.calendarCheck,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    weeklyIn == null
                        ? AppStrings.profileWeeklyAfterFirst.trans
                        : AppStrings.profileWeeklyIn
                            .transNamed({'days': '$weeklyIn'}),
                    style: muted,
                  ),
                ),
              ]),
          ],
        ),
      ),
    );
  }
}
