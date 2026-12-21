import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/core/components/word_popover/controller/word_card_bloc.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card_header.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/components/status_views.dart';

/// Same shape as the loaded card, so nothing jumps when the meaning arrives.
class WordCardLoading extends StatelessWidget {
  const WordCardLoading({super.key, required this.quick});
  final String quick;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rtl =
        context.select((AppControllerBloc b) => b.state.settings.native.isRtl);
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WordCardHeader(word: context.read<WordCardBloc>().word),
            const SizedBox(height: 14),
            if (quick.isNotEmpty)
              Text(quick,
                  textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w700))
            else
              const Skeleton(width: 170, height: 20),
            const SizedBox(height: 10),
            const Skeleton(height: 12),
            const SizedBox(height: 6),
            const Skeleton(width: 210, height: 12),
            const SizedBox(height: 16),
            Row(children: [
              const Expanded(child: Skeleton(height: 44, radius: 14)),
              const SizedBox(width: 10),
              Text(
                  quick.isEmpty
                      ? AppStrings.wordLoading.trans
                      : AppStrings.wordLoadingContext.trans,
                  style:
                      TextStyle(color: scheme.onSurfaceVariant, fontSize: 13)),
            ]),
          ]),
    );
  }
}
