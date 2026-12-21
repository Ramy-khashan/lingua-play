import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';
import 'package:lingua_play/core/components/shadowing/widget/shadow_buttons.dart';
import 'package:lingua_play/core/components/shadowing/widget/shadow_hint.dart';
import 'package:lingua_play/core/components/shadowing/widget/shadow_result.dart';
import 'package:lingua_play/core/components/shadowing/widget/shadow_target_text.dart';
import 'package:lingua_play/core/components/shadowing/widget/shadow_waveform.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Speak the sentence: live waveform, then each word coloured green
/// (right), amber (close) or red (missed), plus a score.
Future<void> showShadowingSheet(BuildContext context, String sentence,
        {Future<void> Function()? playOriginal, bool autoStart = false}) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BlocProvider(
        create: (_) {
          final bloc = ShadowingBloc(sl(), sl(), sl(), sentence: sentence);
          if (autoStart) bloc.add(const ShadowingRecordPressed());
          return bloc;
        },
        child: ShadowingSheet(playOriginal: playOriginal),
      ),
    );

class ShadowingSheet extends StatelessWidget {
  const ShadowingSheet({super.key, this.playOriginal});
  final Future<void> Function()? playOriginal;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      // Scrolls when the phone is sideways and the sheet is taller than
      // the screen.
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(AppStrings.shadowTitle.trans,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            const ShadowTargetText(),
            const SizedBox(height: 18),
            const ShadowWaveform(),
            const SizedBox(height: 16),
            ShadowButtons(playOriginal: playOriginal),
            const SizedBox(height: 10),
            const ShadowHint(),
            const ShadowResult(),
          ],
        ),
      ),
    );
  }
}
