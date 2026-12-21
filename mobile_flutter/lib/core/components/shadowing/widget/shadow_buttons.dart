import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/shadowing/controller/shadowing_bloc.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/voice_service.dart';

/// Hear the original, the big mic, and hear it slowly.
class ShadowButtons extends StatelessWidget {
  const ShadowButtons({super.key, this.playOriginal});
  final Future<void> Function()? playOriginal;

  @override
  Widget build(BuildContext context) {
    final sentence = context.read<ShadowingBloc>().sentence;
    return Row(children: [
      Expanded(
        child: _SideButton(
          icon: AppIcons.arrowCounterClockwise,
          label: AppStrings.shadowOriginal.trans,
          onTap: playOriginal,
        ),
      ),
      const _MicButton(),
      Expanded(
        child: _SideButton(
          icon: AppIcons.personSimpleWalk,
          label: AppStrings.shadowSlow.trans,
          onTap: () => sl<TtsService>().speak(sentence, rate: 0.3),
        ),
      ),
    ]);
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton();

  @override
  Widget build(BuildContext context) {
    final lp = Lp.of(context);
    final (listening, level) = context.select((ShadowingBloc b) => (
          b.state.listening,
          b.state.levels.isEmpty ? 0.0 : b.state.levels.last
        ));
    final bloc = context.read<ShadowingBloc>();
    return Semantics(
      button: true,
      label: listening
          ? AppStrings.shadowStop.trans
          : AppStrings.shadowRecord.trans,
      child: GestureDetector(
        onTap: () => bloc.add(listening
            ? const ShadowingStopPressed()
            : const ShadowingRecordPressed()),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lp.accent,
            boxShadow: [
              BoxShadow(
                color: lp.accent.withValues(alpha: listening ? 0.45 : 0.25),
                blurRadius: listening ? 18 + 22 * level : 12,
                spreadRadius: listening ? 2 + 8 * level : 0,
              ),
            ],
          ),
          child: Icon(listening ? AppIcons.stopFill : AppIcons.microphoneFill,
              color: lp.onAccent, size: 36),
        ),
      ),
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.icon, required this.label, this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        IconButton.outlined(onPressed: onTap, icon: Icon(icon), tooltip: label),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ]);
}
