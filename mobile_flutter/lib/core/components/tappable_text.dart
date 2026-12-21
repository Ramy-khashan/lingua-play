import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:lingua_play/core/funcations/text_utils.dart';
import 'package:lingua_play/config/theme/app_theme.dart';

/// Renders foreign-language text where every word is tappable.
/// Always left-to-right, even inside the Arabic (RTL) UI.
///
/// [onWordTap] gets the word and its box on screen (for anchoring a popover);
/// the word stays highlighted until the returned future completes.
class TappableText extends StatefulWidget {
  const TappableText(
    this.text, {
    super.key,
    required this.onWordTap,
    this.style,
    this.textAlign = TextAlign.start,
    this.highlightLemmas = const {},
    this.activeColor,
    this.activeTextColor,
    this.leadingIndent = 0,
  });

  final String text;
  final Future<void> Function(String word, Rect anchor) onWordTap;
  final TextStyle? style;
  final TextAlign textAlign;

  /// Words the user already saved get a subtle dotted underline.
  final Set<String> highlightLemmas;

  /// Tapped-word colours; the theme's highlight when null.
  final Color? activeColor;
  final Color? activeTextColor;

  /// Book-style first-line indent, in logical pixels.
  final double leadingIndent;

  @override
  State<TappableText> createState() => _TappableTextState();
}

class _TappableTextState extends State<TappableText> {
  final List<TapGestureRecognizer> _recognizers = [];
  final _textKey = GlobalKey();
  int? _active;

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  /// Global box of the characters [start, end), or a small box at [fallback].
  Rect _boxOf(int start, int end, Offset fallback) {
    final ro = _textKey.currentContext?.findRenderObject();
    if (ro is RenderParagraph && ro.attached) {
      final boxes = ro.getBoxesForSelection(
          TextSelection(baseOffset: start, extentOffset: end));
      if (boxes.isNotEmpty) {
        var r = boxes.first.toRect();
        for (final b in boxes.skip(1)) {
          r = r.expandToInclude(b.toRect());
        }
        return MatrixUtils.transformRect(ro.getTransformTo(null), r);
      }
    }
    return Rect.fromCenter(center: fallback, width: 2, height: 24);
  }

  @override
  Widget build(BuildContext context) {
    _disposeRecognizers();
    final lp = Lp.of(context);
    final base = widget.style ?? DefaultTextStyle.of(context).style;
    final tokens = tokenize(widget.text);
    final spans = <InlineSpan>[
      if (widget.leadingIndent > 0)
        WidgetSpan(child: SizedBox(width: widget.leadingIndent)),
    ];

    // The indent is one placeholder character in the laid-out text.
    var offset = widget.leadingIndent > 0 ? 1 : 0;
    for (var i = 0; i < tokens.length; i++) {
      final t = tokens[i];
      final start = offset;
      offset += t.text.length;
      if (!t.isWord) {
        spans.add(TextSpan(text: t.text));
        continue;
      }
      final index = i;
      final end = offset;
      var tapAt = Offset.zero;
      final rec = TapGestureRecognizer()
        ..onTapDown = ((d) => tapAt = d.globalPosition)
        ..onTap = () async {
          setState(() => _active = index);
          await widget.onWordTap(t.text, _boxOf(start, end, tapAt));
          if (mounted) setState(() => _active = null);
        };
      _recognizers.add(rec);
      final known = widget.highlightLemmas.contains(normalizeWord(t.text));
      final active = _active == index;
      spans.add(TextSpan(
        text: t.text,
        recognizer: rec,
        style: TextStyle(
          backgroundColor: active ? widget.activeColor ?? lp.highlightBg : null,
          color: active ? widget.activeTextColor ?? lp.highlightFg : null,
          decoration: known && !active ? TextDecoration.underline : null,
          decorationColor: lp.accent,
          decorationStyle: TextDecorationStyle.dotted,
        ),
      ));
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text.rich(
        TextSpan(style: base, children: spans),
        key: _textKey,
        textAlign: widget.textAlign,
      ),
    );
  }
}
