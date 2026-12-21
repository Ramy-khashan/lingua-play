import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/router/app_router_key.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/profile/profile/controller/profile_bloc.dart';

/// Shown while words are waiting for review.
class DueCard extends StatelessWidget {
  const DueCard({super.key});

  @override
  Widget build(BuildContext context) {
    final due = context.select((ProfileBloc b) => b.state.dueCount);
    if (due == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Card(
        color: AppColors.streak.withValues(alpha: 0.12),
        child: ListTile(
          leading: const Icon(AppIcons.cards, color: AppColors.streak),
          title: Text(AppStrings.profileDueTitle.transNamed({'n': '$due'}),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(AppStrings.profileDueSub.trans),
          trailing: Icon(Directionality.of(context) == TextDirection.rtl
              ? AppIcons.caretLeft
              : AppIcons.caretRight),
          onTap: () => RouterHandler.navigate(context, AppRouterKeys.review),
        ),
      ),
    );
  }
}
