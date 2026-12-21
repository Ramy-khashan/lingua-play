import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/modules/common/on_boarding/controller/on_boarding_bloc.dart';
import 'package:lingua_play/modules/common/on_boarding/view/widget/language_choice.dart';

class NativeLanguageGrid extends StatelessWidget {
  const NativeLanguageGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final picked = context.select((OnBoardingBloc b) => b.state.native);
    return GridView(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisExtent: 60,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      children: [
        for (final l in NativeLanguage.values)
          LanguageChoice(
            selected: l == picked,
            onTap: () =>
                context.read<OnBoardingBloc>().add(OnBoardingNativePicked(l)),
            child: Text(l.nativeName,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ),
      ],
    );
  }
}
