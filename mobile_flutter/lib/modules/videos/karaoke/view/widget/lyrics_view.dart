import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/native_direction.dart';
import 'package:lingua_play/core/repository/models/song.dart';
import 'package:lingua_play/modules/videos/karaoke/controller/karaoke_bloc.dart';

/// The line to sing, large, filling from left to right over its time;
/// the line before fades above, the next ones wait below.
class LyricsView extends StatelessWidget {
  const LyricsView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<KaraokeBloc>().state;
    final lines = state.lines;
    final i = state.current;
    final running = state.phase == KaraokePhase.singing;
    LyricLine? at(int j) => j >= 0 && j < lines.length ? lines[j] : null;
    final cur = at(i);
    final end = at(i + 1)?.start ??
        (cur?.start ?? Duration.zero) + const Duration(seconds: 5);
    final base = Theme.of(context).textTheme;

    return LayoutBuilder(builder: (context, box) {
      // Little height (phone sideways): the line before and the third line go.
      final compact = box.maxHeight < 260;
      return ClipRect(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: AnimatedSwitcher(
                  duration: Duration(
                      milliseconds:
                          MediaQuery.disableAnimationsOf(context) ? 0 : 260),
                  transitionBuilder: (child, a) => FadeTransition(
                    opacity: a,
                    child: SlideTransition(
                      position:
                          Tween(begin: const Offset(0, 0.12), end: Offset.zero)
                              .animate(a),
                      child: child,
                    ),
                  ),
                  child: Column(
                    key: ValueKey(i),
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!compact) ...[
                        _Line(at(i - 1)?.text ?? '',
                            style: base.bodyLarge, opacity: 0.4),
                        const SizedBox(height: 14),
                      ],
                      if (cur == null)
                        _Line('♪', style: base.headlineMedium, opacity: 0.6)
                      else
                        _SweepLine(
                          text: cur.text,
                          start: cur.start + state.offset,
                          end: end + state.offset,
                          position: state.position,
                          running: running,
                        ),
                      const SizedBox(height: 14),
                      _Line(at(i + 1)?.text ?? '',
                          style: base.titleLarge, opacity: 0.6),
                      if (!compact) ...[
                        const SizedBox(height: 8),
                        _Line(at(i + 2)?.text ?? '',
                            style: base.titleMedium, opacity: 0.35),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {this.style, this.opacity = 1});
  final String text;
  final TextStyle? style;
  final double opacity;

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: opacity,
        child: Text(text,
            textDirection: TextDirection.ltr,
            textAlign: context.startAlign,
            style:
                style?.copyWith(fontFamily: Brand.readingFont, height: 1.35)),
      );
}

/// Fills the line with colour as the song moves through it. Between
/// position updates the fill keeps moving on its own, so it stays smooth.
class _SweepLine extends StatefulWidget {
  const _SweepLine({
    required this.text,
    required this.start,
    required this.end,
    required this.position,
    required this.running,
  });
  final String text;
  final Duration start;
  final Duration end;
  final Duration position;
  final bool running;

  @override
  State<_SweepLine> createState() => _SweepLineState();
}

class _SweepLineState extends State<_SweepLine>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((_) => setState(() {}));
  final _clock = Stopwatch();

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(_SweepLine old) {
    super.didUpdateWidget(old);
    if (old.position != widget.position || old.running != widget.running) {
      _sync();
    }
  }

  void _sync() {
    _clock
      ..reset()
      ..start();
    if (widget.running && !_ticker.isActive) _ticker.start();
    if (!widget.running && _ticker.isActive) _ticker.stop();
  }

  double get _progress {
    final span = (widget.end - widget.start).inMilliseconds;
    if (span <= 0) return 1;
    final drift = widget.running
        ? Duration(milliseconds: _clock.elapsedMilliseconds.clamp(0, 1000))
        : Duration.zero;
    final done = (widget.position + drift - widget.start).inMilliseconds;
    return (done / span).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = MediaQuery.disableAnimationsOf(context) ? 1.0 : _progress;
    final style = Theme.of(context).textTheme.headlineSmall?.copyWith(
        fontFamily: Brand.readingFont,
        fontWeight: FontWeight.w700,
        height: 1.3);
    // A wrapped line fills row by row, not all rows at once.
    return LayoutBuilder(builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(text: widget.text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: box.maxWidth);
      final rows = <(String, double)>[];
      final metrics = painter.computeLineMetrics();
      var offset = 0;
      for (var i = 0; i < metrics.length && offset < widget.text.length; i++) {
        final range = painter.getLineBoundary(TextPosition(offset: offset));
        if (range.end <= offset) break;
        rows.add((
          widget.text.substring(range.start, range.end).trim(),
          metrics[i].width
        ));
        offset = range.end;
      }
      painter.dispose();
      final total = rows.fold<double>(0, (a, r) => a + r.$2);
      final fills = <double>[];
      var before = 0.0;
      for (final (_, width) in rows) {
        fills.add(
            width <= 0 ? 1 : ((p * total - before) / width).clamp(0.0, 1.0));
        before += width;
      }
      return Column(
        // Start follows the page direction, like context.startAlign.
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++)
            _Row(text: rows[i].$1, style: style, fill: fills[i]),
        ],
      );
    });
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.text, required this.style, required this.fill});
  final String text;
  final TextStyle? style;
  final double fill;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (r) => LinearGradient(
        colors: [
          scheme.primary,
          scheme.primary,
          scheme.onSurface,
          scheme.onSurface
        ],
        stops: [0, fill, fill, 1],
      ).createShader(r),
      child: Text(text,
          maxLines: 1,
          softWrap: false,
          textDirection: TextDirection.ltr,
          style: style),
    );
  }
}
