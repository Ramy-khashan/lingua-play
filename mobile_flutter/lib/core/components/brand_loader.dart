import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// The app's loading indicator, drawn from the logo: the front bubble plays a
/// video while the gold bubble behind "types" a reply (three bouncing dots),
/// like a chat partner answering. Static when the system asks for reduced motion.
class BrandLoader extends StatefulWidget {
  const BrandLoader(
      {super.key,
      this.size = 64,
      this.label,
      this.onDark,
      this.animate = true});

  /// False draws the still logo (used in the wordmark).
  final bool animate;

  final double size;

  /// Optional line under the mark ("بجهّز السؤال…").
  final String? label;

  /// Force the dark-background palette (e.g. over a video). Defaults to the theme.
  final bool? onDark;

  @override
  State<BrandLoader> createState() => _BrandLoaderState();
}

class _BrandLoaderState extends State<BrandLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1250));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.animate || MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
      _c.value = widget.animate ? 0.3 : 0.75;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        widget.onDark ?? Theme.of(context).brightness == Brightness.dark;
    final mark = Semantics(
      label: widget.animate
          ? (widget.label ?? AppStrings.loading.trans)
          : 'LinguaPlay',
      child: SizedBox.square(
        dimension: widget.size,
        child: RepaintBoundary(
          child: CustomPaint(painter: _LogoPainter(_c, dark: dark)),
        ),
      ),
    );
    if (widget.label == null) return mark;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      mark,
      const SizedBox(height: 14),
      Text(
        widget.label!,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: dark && widget.onDark == true
              ? Colors.white70
              : Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ]);
  }
}

/// A centered [BrandLoader] for whole screens / sections.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label, this.size = 64});
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BrandLoader(label: label, size: size),
        ),
      );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter(this.t, {required this.dark}) : super(repaint: t);
  final Animation<double> t;
  final bool dark;

  // Geometry of the app icon, in units of the icon's size (see assets/icon).
  static const _back = (cx: 0.62, cy: 0.35, w: 0.40, h: 0.31);
  static const _front = (cx: 0.45, cy: 0.57, w: 0.52, h: 0.40);
  static const _gap = 0.026;

  static Path _bubble(double cx, double cy, double w, double h,
      {required bool tailLeft}) {
    final x0 = cx - w / 2, y0 = cy - h / 2, x1 = cx + w / 2, y1 = cy + h / 2;
    final p = Path()
      ..addRRect(RRect.fromLTRBR(x0, y0, x1, y1, Radius.circular(h * 0.32)));
    if (tailLeft) {
      final tx = x0 + w * 0.20;
      p.addPolygon([
        Offset(tx, y1 - 0.004),
        Offset(tx + w * 0.18, y1 - 0.004),
        Offset(tx - w * 0.05, y1 + h * 0.30)
      ], true);
    } else {
      final tx = x1 - w * 0.20;
      p.addPolygon([
        Offset(tx, y1 - 0.004),
        Offset(tx - w * 0.18, y1 - 0.004),
        Offset(tx + w * 0.05, y1 + h * 0.30)
      ], true);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final v = t.value; // 0..1
    final wave = math.sin(v * 2 * math.pi);

    // The glyph spans ~0.19..0.82 × 0.195..0.89 of the icon; fit it to the box.
    const span = 0.72;
    final s = size.width / span;
    canvas.save();
    canvas.translate(size.width / 2 - 0.505 * s, size.height / 2 - 0.54 * s);
    canvas.scale(s);

    final frontColor = dark ? Colors.white : Brand.indigo;
    final playColor = dark ? Brand.indigo : Colors.white;

    // Back bubble (gold) breathes a little, as if talking.
    canvas.saveLayer(const Rect.fromLTRB(0, 0, 1, 1), Paint());
    final pulse = 1 + 0.035 * wave;
    canvas.save();
    canvas.translate(_back.cx, _back.cy);
    canvas.scale(pulse);
    canvas.translate(-_back.cx, -_back.cy);
    canvas.drawPath(
        _bubble(_back.cx, _back.cy, _back.w, _back.h, tailLeft: false),
        Paint()..color = Brand.gold);

    // Typing dots.
    final dot = Paint()..color = const Color(0xFF2B2280);
    for (var i = 0; i < 3; i++) {
      final phase = (v - i * 0.16) % 1.0;
      final hop = phase < 0.45 ? math.sin(phase / 0.45 * math.pi) : 0.0;
      dot.color = const Color(0xFF2B2280).withValues(alpha: 0.45 + 0.55 * hop);
      canvas.drawCircle(
        Offset(_back.cx - 0.035 + i * 0.068, _back.cy - 0.04 - 0.028 * hop),
        0.024,
        dot,
      );
    }
    canvas.restore();

    // Cut a gap around the front bubble so it reads on top on any background.
    canvas.drawPath(
      _bubble(_front.cx, _front.cy, _front.w + 2 * _gap, _front.h + 2 * _gap,
          tailLeft: true),
      Paint()..blendMode = BlendMode.clear,
    );
    canvas.restore();

    // Front bubble + play triangle.
    canvas.drawPath(
        _bubble(_front.cx, _front.cy, _front.w, _front.h, tailLeft: true),
        Paint()..color = frontColor);
    final ph = _front.h * 0.46;
    final px = _front.cx - ph * 0.30, py = _front.cy;
    final play = Path()
      ..moveTo(px, py - ph / 2)
      ..lineTo(px, py + ph / 2)
      ..lineTo(px + ph * 0.86, py)
      ..close();
    canvas.drawPath(
        play,
        Paint()
          ..color = playColor
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.fill);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.dark != dark;
}
