import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/adaptive_page.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/components/status_views.dart';
import 'package:lingua_play/core/components/word_popover/word_popover.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/songs_repository.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// The AI's report after the song: score, summary, every line by how it
/// went (tap to hear it again), and the words to practise.
class SongReportView extends StatelessWidget {
  const SongReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<KaraokeBloc>().state;
    final report = state.report!;
    final results = {for (final r in report.lines) r.index: r};
    final bloc = context.read<KaraokeBloc>();
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        AdaptivePage(
          maxWidth: 640,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ScoreHeader(
                  score: report.score, newBest: state.newBest, xp: state.xp),
              if (report.summary.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(report.summary,
                      textDirection: context.nativeDirection,
                      style: Theme.of(context).textTheme.bodyLarge),
                ),
              if (report.words.isNotEmpty) ...[
                SectionTitle(AppStrings.songsWordsToPractice.trans),
                for (final w in report.words) _WordTipTile(tip: w),
              ],
              SectionTitle(AppStrings.songsLineByLine.trans),
              Text(AppStrings.songsTapLine.trans,
                  style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 6),
              for (var i = 0; i < state.lines.length; i++)
                _LineRow(
                  text: state.lines[i].text,
                  result: results[i],
                  onTap: () => bloc.add(KaraokeLinePlayed(i)),
                ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () => bloc.add(const KaraokeRestartPressed()),
                icon: const Icon(AppIcons.microphoneStage),
                label: Text(AppStrings.songsSingAgain.trans),
              ),
              TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(AppIcons.musicNotes),
                label: Text(AppStrings.songsChooseAnother.trans),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ScoreHeader extends StatelessWidget {
  const _ScoreHeader(
      {required this.score, required this.newBest, required this.xp});
  final int score;
  final bool newBest;
  final int xp;

  @override
  Widget build(BuildContext context) {
    final lp = Lp.of(context);
    final color = score >= 75 ? lp.good : (score >= 45 ? lp.close : lp.bad);
    final text = Theme.of(context).textTheme;
    return Row(children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score.toDouble()),
        duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 900),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => SizedBox.square(
          dimension: 84,
          child: Stack(alignment: Alignment.center, children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: v / 100,
                strokeWidth: 7,
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
            ),
            Text('${v.round()}',
                style:
                    text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
          ]),
        ),
      ),
      const SizedBox(width: 16),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(AppStrings.songsScore.trans, style: text.titleMedium),
          const SizedBox(height: 4),
          Wrap(spacing: 8, runSpacing: 4, children: [
            Chip(
              avatar: const Icon(AppIcons.lightning, size: 16),
              label: Text(AppStrings.songsXp.transNamed({'xp': '$xp'})),
              visualDensity: VisualDensity.compact,
            ),
            if (newBest)
              Chip(
                avatar: const Icon(AppIcons.trophy, size: 16),
                label: Text(AppStrings.songsNewBest.trans),
                visualDensity: VisualDensity.compact,
              ),
          ]),
        ]),
      ),
    ]);
  }
}

class _LineRow extends StatelessWidget {
  const _LineRow(
      {required this.text, required this.result, required this.onTap});
  final String text;
  final LineResult? result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lp = Lp.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = result?.status ?? LineStatus.missed;
    final (color, icon, label) = switch (status) {
      LineStatus.right => (
          lp.good,
          AppIcons.checkCircle,
          AppStrings.songsRight
        ),
      LineStatus.wrong => (
          lp.close,
          AppIcons.warningCircle,
          AppStrings.songsWrong
        ),
      LineStatus.missed => (
          scheme.outline,
          AppIcons.xCircle,
          AppStrings.songsMissed
        ),
    };
    final heard = result?.heard ?? '';
    final note = result?.note ?? '';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            border:
                BorderDirectional(start: BorderSide(color: color, width: 4)),
          ),
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Tooltip(
                  message: label.trans,
                  child: Icon(icon, size: 18, color: color)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(text,
                    textDirection: TextDirection.ltr,
                    textAlign: context.startAlign,
                    style: const TextStyle(
                        fontFamily: Brand.readingFont,
                        fontWeight: FontWeight.w600)),
              ),
              Icon(AppIcons.play, size: 16, color: scheme.onSurfaceVariant),
            ]),
            if (status == LineStatus.wrong && heard.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                    AppStrings.songsHeard
                        .transNamed({'text': '\u2068$heard\u2069'}),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant)),
              ),
            if (note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(note,
                    textDirection: context.nativeDirection,
                    style: Theme.of(context).textTheme.bodySmall),
              ),
          ]),
        ),
      ),
    );
  }
}

class _WordTipTile extends StatelessWidget {
  const _WordTipTile({required this.tip});
  final WordTip tip;

  void _open(BuildContext context) {
    final box = context.findRenderObject()! as RenderBox;
    final at = box.localToGlobal(Offset.zero) & box.size;
    final song = context.read<KaraokeBloc>().song;
    showWordPopover(context,
        anchor: at,
        word: tip.word,
        sentence: tip.word,
        sourceType: 'video',
        sourceTitle: '${song.title} · ${song.artist}');
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 3),
      child: ListTile(
        onTap: () => _open(context),
        title: Text.rich(
          TextSpan(children: [
            TextSpan(
                text: tip.word,
                style: const TextStyle(
                    fontFamily: Brand.readingFont,
                    fontWeight: FontWeight.w700)),
            if (tip.ipa.isNotEmpty)
              TextSpan(
                  text: '  ${tip.ipa}',
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
          textDirection: TextDirection.ltr,
          textAlign: context.startAlign,
        ),
        subtitle: tip.tip.isEmpty
            ? null
            : Text(tip.tip, textDirection: context.nativeDirection),
        trailing: const Icon(AppIcons.bookOpenText, size: 18),
      ),
    );
  }
}
