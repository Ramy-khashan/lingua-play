import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/tests/hub/controller/tests_hub_bloc.dart';

/// The weekly test (with when it's due) and the full level test.
class FullTestsRow extends StatelessWidget {
  const FullTestsRow({super.key});

  @override
  Widget build(BuildContext context) {
    final weeklyIn = context.select((TestsHubBloc b) => b.state.weeklyIn);
    void open(TestKind kind) =>
        RouterHandler.navigate(context, AppRouterKeys.assessment, extra: kind);
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: _BigTestCard(
            icon: AppIcons.calendarCheck,
            title: AppStrings.testsWeekly.trans,
            subtitle: weeklyIn == null
                ? AppStrings.testsWeeklyAfterFirst.trans
                : weeklyIn <= 0
                    ? AppStrings.testsWeeklyReady.trans
                    : AppStrings.testsWeeklyIn
                        .transNamed({'days': '$weeklyIn'}),
            highlight: weeklyIn != null && weeklyIn <= 0,
            onTap: () => open(TestKind.weekly),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _BigTestCard(
            icon: AppIcons.target,
            title: AppStrings.testsPlacement.trans,
            subtitle: AppStrings.testsPlacementSub.trans,
            onTap: () => open(TestKind.placement),
          ),
        ),
      ]),
    );
  }
}

class _BigTestCard extends StatelessWidget {
  const _BigTestCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      color: highlight ? scheme.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: scheme.primary, size: 28),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(subtitle,
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}
