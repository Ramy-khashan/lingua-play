import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';
import 'package:lingua_play/modules/videos/karaoke/view/widget/lyrics_view.dart';

/// Before singing: headphones and recording notice, start, other version,
/// and a look at the first lines.
class KaraokeIntro extends StatelessWidget {
  const KaraokeIntro({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<KaraokeBloc>().state;
    final scheme = Theme.of(context).colorScheme;
    final bloc = context.read<KaraokeBloc>();
    final panel = AdaptivePage(
      maxWidth: 560,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (state.lyrics?.synced == false)
          _Note(icon: AppIcons.sparkle, text: AppStrings.songsAiLyrics.trans),
        _Note(
            icon: AppIcons.headphones, text: AppStrings.songsHeadphones.trans),
        _Note(
            icon: AppIcons.microphone,
            text: AppStrings.songsRecordingNote.trans),
        if (state.error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(state.error,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: scheme.error, fontWeight: FontWeight.w600)),
          ),
        if (state.micBlocked)
          TextButton.icon(
            onPressed: () => bloc.add(const KaraokeMicSettingsPressed()),
            icon: const Icon(AppIcons.gear),
            label: Text(AppStrings.songsOpenSettings.trans),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => bloc.add(const KaraokeStartPressed()),
            icon: const Icon(AppIcons.microphoneStage),
            label: Text(AppStrings.songsStart.trans),
          ),
        ),
        if (state.hasOtherVersion)
          TextButton.icon(
            onPressed: () => bloc.add(const KaraokeOtherVersionPressed()),
            icon: const Icon(AppIcons.arrowClockwise),
            label: Text(AppStrings.songsOtherVersion.trans),
          ),
      ]),
    );
    // Short pane (phone sideways): the notes and buttons only, scrollable.
    return LayoutBuilder(
      builder: (context, box) => box.maxHeight < 420
          ? SingleChildScrollView(child: panel)
          : Column(children: [const Expanded(child: LyricsView()), panel]),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: color))),
      ]),
    );
  }
}
