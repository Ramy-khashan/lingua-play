import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';
import 'package:lingua_play/modules/profile/settings/controller/settings_bloc.dart';

/// Level picked by hand, or measured again with the placement test.
class LevelSection extends StatelessWidget {
  const LevelSection({super.key});

  @override
  Widget build(BuildContext context) {
    final (level, failed) = context.select(
        (SettingsBloc b) => (b.state.settings.level, b.state.levelError));
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              for (final l in cefrLevels)
                ButtonSegment(value: l, label: Text(l)),
            ],
            selected: {level},
            onSelectionChanged: (v) =>
                context.read<SettingsBloc>().add(SettingsLevelChanged(v.first)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            (failed
                    ? AppStrings.settingsLevelFailed
                    : AppStrings.settingsLevelNote)
                .trans,
            style: TextStyle(
                fontSize: 12,
                color: failed ? scheme.error : scheme.onSurfaceVariant),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => RouterHandler.navigate(
              context, AppRouterKeys.assessment,
              extra: TestKind.placement),
          icon: const Icon(AppIcons.target),
          label: Text(AppStrings.settingsRetakePlacement.trans),
        ),
      ],
    );
  }
}
