import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/review/controller/review_bloc.dart';

/// Nothing due, or how the session went.
class ReviewSummary extends StatelessWidget {
  const ReviewSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.read<ReviewBloc>().state;
    final empty = state.done == 0;
    return EmptyState(
      icon: empty ? AppIcons.sealCheck : AppIcons.trophy,
      title:
          (empty ? AppStrings.reviewNothingDue : AppStrings.reviewDone).trans,
      subtitle: empty
          ? null
          : AppStrings.reviewDoneBody.transNamed({
              'n': '${state.done}',
              'forgot': '${state.forgot}',
              'xp': '${state.done * Xp.review}',
            }),
      action: FilledButton(
        onPressed: () => RouterHandler.pop(context),
        child: Text(AppStrings.reviewOk.trans),
      ),
    );
  }
}
