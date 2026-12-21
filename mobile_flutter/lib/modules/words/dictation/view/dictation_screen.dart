import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/brand_loader.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/router_handler.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/dictation/controller/dictation_bloc.dart';
import 'package:lingua_play/modules/words/dictation/view/widget/dictation_body.dart';

/// Hear a sentence, type it, see which words were right.
class DictationScreen extends StatelessWidget {
  const DictationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const _DictationTitle()),
      body: SafeArea(
        top: false,
        child: BlocBuilder<DictationBloc, DictationState>(
          buildWhen: (previous, current) =>
              previous.status != current.status ||
              previous.finished != current.finished,
          builder: (context, state) => switch (state.status) {
            RequestStatus.failed => ErrorBox(
                message: state.error,
                onRetry: () =>
                    context.read<DictationBloc>().add(const DictationStarted()),
              ),
            RequestStatus.success when state.noWords => EmptyState(
                icon: AppIcons.keyboard,
                title: AppStrings.dictationNoWords.trans,
              ),
            RequestStatus.success when state.finished => EmptyState(
                icon: AppIcons.trophy,
                title: AppStrings.dictationScore.transNamed({
                  'good': '${state.good}',
                  'total': '${state.items.length}'
                }),
                action: FilledButton(
                  onPressed: () => RouterHandler.pop(context),
                  child: Text(AppStrings.reviewOk.trans),
                ),
              ),
            RequestStatus.success => const AdaptivePage(
                maxWidth: 640,
                child: DictationBody(),
              ),
            _ => const LoadingView(),
          },
        ),
      ),
    );
  }
}

class _DictationTitle extends StatelessWidget {
  const _DictationTitle();

  @override
  Widget build(BuildContext context) {
    final (index, total) = context
        .select((DictationBloc b) => (b.state.index, b.state.items.length));
    return Text(total == 0 || index >= total
        ? AppStrings.wordsDictation.trans
        : AppStrings.dictationOf
            .transNamed({'n': '${index + 1}', 'total': '$total'}));
  }
}
