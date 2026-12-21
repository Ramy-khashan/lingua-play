import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_constant.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/ai_tutor.dart';
import 'package:lingua_play/core/repository/settings_repository.dart';
import 'package:lingua_play/modules/books/reader/controller/reader_bloc.dart';
import 'package:lingua_play/core/components/ai_result_sheet.dart';

/// Tools for one paragraph: read aloud, translate, simplify, the business
/// idea, and grammar.
Future<void> showParagraphActions(BuildContext context, int index) {
  final bloc = context.read<ReaderBloc>();
  return showModalBottomSheet(
    context: context,
    builder: (_) => BlocProvider.value(
      value: bloc,
      child: ParagraphActionsSheet(index: index, readerContext: context),
    ),
  );
}

class ParagraphActionsSheet extends StatelessWidget {
  const ParagraphActionsSheet(
      {super.key, required this.index, required this.readerContext});
  final int index;

  /// Results open over the reader after this sheet closes.
  final BuildContext readerContext;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ReaderBloc>();
    final text = bloc.state.paragraphs[index];
    final s = sl<SettingsRepository>().current;
    final tutor = sl<AiTutor>();
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _Action(
            icon: AppIcons.speakerHigh,
            label: AppStrings.paraReadAloud.trans,
            onTap: () => bloc.add(ReaderReadAloudPressed(index)),
          ),
          _Action(
            icon: AppIcons.translate,
            label: AppStrings.paraTranslate.trans,
            ai: true,
            onTap: () => showAiResultSheet(readerContext,
                title: AppStrings.paraTranslationTitle.trans,
                task: () => tutor.translate(text, s.lang)),
          ),
          _Action(
            icon: AppIcons.magicWand,
            label: AppStrings.paraSimplify.transNamed({'level': s.level}),
            ai: true,
            onTap: () => showAiResultSheet(readerContext,
                title: AppStrings.paraSimplifiedTitle
                    .transNamed({'level': s.level}),
                ltr: true,
                task: () => tutor.simplify(text, s.lang, s.level)),
          ),
          _Action(
            icon: AppIcons.lightbulb,
            label: AppStrings.paraBusiness.trans,
            ai: true,
            onTap: () => showAiResultSheet(readerContext,
                title: AppStrings.paraBusinessTitle.trans,
                task: () => tutor.summarizeForBusiness(text, s.lang)),
          ),
          _Action(
            icon: AppIcons.graduationCap,
            label: AppStrings.paraExplain.trans,
            ai: true,
            onTap: () => showAiResultSheet(readerContext,
                title: AppStrings.paraExplainTitle.trans,
                task: () => tutor.explainSentence(text, s.lang, s.level)),
          ),
        ]),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(
      {required this.icon,
      required this.label,
      required this.onTap,
      this.ai = false});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Needs the AI key.
  final bool ai;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: !ai || Env.hasAi,
      leading: Icon(icon),
      title: Text(label),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }
}
