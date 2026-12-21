import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// This week's XP among the learners.
class Leaderboard extends StatelessWidget {
  const Leaderboard({super.key});

  static const _medals = [Brand.gold, Color(0xFFA8B0BD), Color(0xFFCD7F4F)];

  @override
  Widget build(BuildContext context) {
    final (rows, error, me) = context.select(
        (ProfileBloc b) => (b.state.board, b.state.boardError, b.state.myId));
    final scheme = Theme.of(context).colorScheme;
    if (error.isNotEmpty && rows.isEmpty) {
      return ErrorBox(
        message: error,
        onRetry: () =>
            context.read<ProfileBloc>().add(const ProfileRefreshed()),
      );
    }
    if (rows.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(AppIcons.trophy),
          title: Text(AppStrings.profileBoardEmpty.trans),
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++)
            ListTile(
              leading: SizedBox(
                width: 32,
                child: Center(
                  child: i < 3
                      ? Icon(i == 0 ? AppIcons.crownFill : AppIcons.medalFill,
                          color: _medals[i])
                      : Text('${i + 1}',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              title: Text(rows[i].name,
                  style: TextStyle(
                      fontWeight: rows[i].userId == me
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: rows[i].userId == me ? scheme.primary : null)),
              trailing: Text('${rows[i].xp} XP',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
        ],
      ),
    );
  }
}
