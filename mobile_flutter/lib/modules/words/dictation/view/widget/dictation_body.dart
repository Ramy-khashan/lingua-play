import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/words/dictation/controller/dictation_bloc.dart';
import 'package:lingua_play/modules/words/dictation/view/widget/dictation_marks.dart';

/// Play buttons, the answer box, then the marked sentence.
class DictationBody extends StatefulWidget {
  const DictationBody({super.key});

  @override
  State<DictationBody> createState() => _DictationBodyState();
}

class _DictationBodyState extends State<DictationBody> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DictationBloc>();
    final checked = context.select((DictationBloc b) => b.state.checked);
    return BlocListener<DictationBloc, DictationState>(
      listenWhen: (previous, current) => previous.index != current.index,
      listener: (context, state) => _input.clear(),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton.filled(
              iconSize: 36,
              tooltip: AppStrings.dictationListen.trans,
              onPressed: () => bloc.add(const DictationPlayed()),
              icon: const Icon(AppIcons.speakerHigh),
            ),
            const SizedBox(width: 16),
            IconButton.filledTonal(
              iconSize: 30,
              tooltip: AppStrings.dictationSlow.trans,
              onPressed: () => bloc.add(const DictationPlayed(slow: true)),
              icon: const Icon(AppIcons.personSimpleWalk),
            ),
          ]),
          const SizedBox(height: 24),
          TextField(
            controller: _input,
            textDirection: TextDirection.ltr,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            enabled: !checked,
            decoration:
                InputDecoration(hintText: AppStrings.dictationHint.trans),
          ),
          const SizedBox(height: 16),
          if (!checked)
            FilledButton(
              onPressed: () => bloc.add(DictationChecked(_input.text)),
              child: Text(AppStrings.dictationCheck.trans),
            )
          else ...[
            const DictationMarks(),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => bloc.add(const DictationNextPressed()),
              child: Text(AppStrings.next.trans),
            ),
          ],
        ],
      ),
    );
  }
}
