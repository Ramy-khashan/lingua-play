import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/test_kit/ltr_text.dart';
import 'package:lingua_play/core/components/test_kit/speaking/controller/speaking_bloc.dart';
import 'package:lingua_play/core/components/test_kit/task_card.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// A speaking task: record (in one go or several), see what was heard,
/// then submit the transcript and how long the learner spoke.
class SpeakingRecorder extends StatelessWidget {
  const SpeakingRecorder(
      {super.key,
      required this.task,
      required this.onSubmit,
      this.busy = false});
  final ProductionTask task;
  final void Function(String transcript, int seconds) onSubmit;
  final bool busy;

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => SpeakingBloc(sl(), sl()),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TaskCard(task: task),
          const SizedBox(height: 8),
          Text(
              AppStrings.testsSpeakFor
                  .transNamed({'seconds': '${task.minWords}'}),
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 12)),
          const SizedBox(height: 16),
          _MicButton(busy: busy),
          const SizedBox(height: 10),
          _SpeakingStatus(target: task.minWords),
          const _Heard(),
          const SizedBox(height: 16),
          _SpeakingActions(busy: busy, onSubmit: onSubmit),
        ]),
      );
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.busy});
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SpeakingBloc>();
    final recording = context.select((SpeakingBloc b) => b.state.recording);
    return Center(
      child: Semantics(
        button: true,
        label: recording
            ? AppStrings.testsStopRecording.trans
            : AppStrings.testsRecord.trans,
        child: GestureDetector(
          onTap: busy
              ? null
              : () => bloc.add(recording
                  ? const SpeakingStopPressed()
                  : const SpeakingRecordPressed()),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: recording ? 96 : 84,
            height: recording ? 96 : 84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: recording ? AppColors.bad : Skill.speaking.color,
              boxShadow: [
                if (recording)
                  BoxShadow(
                      color: AppColors.bad.withValues(alpha: 0.4),
                      blurRadius: 24,
                      spreadRadius: 4),
              ],
            ),
            child: Icon(recording ? AppIcons.stopFill : AppIcons.microphoneFill,
                color: Colors.white, size: 40),
          ),
        ),
      ),
    );
  }
}

class _SpeakingStatus extends StatelessWidget {
  const _SpeakingStatus({required this.target});
  final int target;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SpeakingBloc>().state;
    final secs = {'seconds': '${s.seconds}'};
    return Column(children: [
      Text(
        s.recording
            ? AppStrings.testsListeningSecs.transNamed(secs)
            : s.parts.isEmpty
                ? AppStrings.testsTapSpeak.trans
                : AppStrings.testsSpokeSecs.transNamed(secs),
        textAlign: TextAlign.center,
        style: TextStyle(
            fontWeight: FontWeight.w700,
            color: s.seconds >= target ? AppColors.good : null),
      ),
      if (s.error.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(s.error,
              style: const TextStyle(color: AppColors.bad),
              textAlign: TextAlign.center),
        ),
    ]);
  }
}

class _Heard extends StatelessWidget {
  const _Heard();

  @override
  Widget build(BuildContext context) {
    final text = context.select((SpeakingBloc b) => b.state.text);
    if (text.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LtrText(text,
          style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4)),
    );
  }
}

class _SpeakingActions extends StatelessWidget {
  const _SpeakingActions({required this.busy, required this.onSubmit});
  final bool busy;
  final void Function(String transcript, int seconds) onSubmit;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SpeakingBloc>();
    final s = context.watch<SpeakingBloc>().state;
    return Row(children: [
      if (s.parts.isNotEmpty && !s.recording)
        TextButton.icon(
          onPressed: busy ? null : () => bloc.add(const SpeakingResetPressed()),
          icon: const Icon(AppIcons.arrowCounterClockwise),
          label: Text(AppStrings.testsRestart.trans),
        ),
      const Spacer(),
      FilledButton.icon(
        onPressed:
            busy || !s.canSubmit ? null : () => onSubmit(s.text, s.seconds),
        icon: busy
            ? const SizedBox.square(
                dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(AppIcons.paperPlaneRight),
        label: Text(busy
            ? AppStrings.testsAiGrading.trans
            : AppStrings.testsSubmit.trans),
      ),
    ]);
  }
}
