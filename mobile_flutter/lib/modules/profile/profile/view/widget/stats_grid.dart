import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// Streaks, XP, words and time spent.
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProfileBloc>().state;
    final s = state.stats;
    final minutes = s.totalMinutes;
    final time = minutes < 60
        ? AppStrings.profileMinutesShort.transNamed({'n': '$minutes'})
        : AppStrings.profileHoursShort
            .transNamed({'n': (minutes / 60).toStringAsFixed(1)});
    final items = [
      (
        AppIcons.fire,
        AppColors.streak,
        '${s.streak}',
        AppStrings.profileStatStreak
      ),
      (
        AppIcons.medal,
        Brand.gold,
        '${s.bestStreak}',
        AppStrings.profileStatBest
      ),
      (
        AppIcons.lightning,
        AppColors.warn,
        '${s.totalXp}',
        AppStrings.profileStatXp
      ),
      (
        AppIcons.bookmarks,
        Theme.of(context).colorScheme.primary,
        '${state.words.length}',
        AppStrings.profileStatSaved
      ),
      (
        AppIcons.sealCheck,
        AppColors.good,
        '${state.masteredCount}',
        AppStrings.profileStatMastered
      ),
      (
        AppIcons.hourglassMedium,
        const Color(0xFF0D9488),
        time,
        AppStrings.profileStatTime
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) => GridView.count(
        crossAxisCount: constraints.maxWidth >= 520 ? 6 : 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1,
        children: [
          for (final (icon, color, value, label) in items)
            _Stat(icon: icon, color: color, value: value, label: label.trans),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 18)),
              ),
              Text(label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      );
}
