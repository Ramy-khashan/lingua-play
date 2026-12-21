import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/core/components/word_popover/controller/word_card_bloc.dart';
import 'package:lingua_play/core/components/word_popover/widget/word_card.dart';
import 'package:lingua_play/core/funcations/service_locator.dart';

/// Opens the contextual dictionary for [word] (inside [sentence]) as a
/// floating card right under the word, or above it when there is no room.
Future<void> showWordPopover(
  BuildContext context, {
  required Rect anchor,
  required String word,
  required String sentence,
  required String sourceType,
  String? sourceTitle,
}) {
  final navigator = Navigator.of(context);
  // Keep the caller's theme (e.g. the reader's night page) on the card.
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(_PopoverRoute(
    anchor: anchor,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    child: themes.wrap(BlocProvider(
      create: (_) => WordCardBloc(sl(), sl(), sl(), sl(), sl(), sl(),
          word: word,
          sentence: sentence,
          sourceType: sourceType,
          sourceTitle: sourceTitle)
        ..add(const WordCardStarted()),
      child: const WordCard(),
    )),
  ));
}

class _PopoverRoute extends PopupRoute<void> {
  _PopoverRoute(
      {required this.anchor, required this.child, required this.barrierLabel});
  final Rect anchor;
  final Widget child;

  @override
  final String barrierLabel;

  @override
  Color? get barrierColor => Colors.black.withValues(alpha: 0.12);

  @override
  bool get barrierDismissible => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 120);

  @override
  Widget buildPage(
      BuildContext context, Animation<double> a, Animation<double> b) {
    final mq = MediaQuery.of(context);
    return CustomSingleChildLayout(
      delegate:
          _PopoverLayout(anchor: anchor, padding: mq.padding + mq.viewInsets),
      child: child,
    );
  }

  @override
  Widget buildTransitions(BuildContext context, Animation<double> a,
      Animation<double> b, Widget child) {
    final curved = CurvedAnimation(
        parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeIn);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(
          scale: Tween(begin: 0.96, end: 1.0).animate(curved), child: child),
    );
  }
}

class _PopoverLayout extends SingleChildLayoutDelegate {
  _PopoverLayout({required this.anchor, required this.padding});
  final Rect anchor;
  final EdgeInsets padding;

  static const _margin = 12.0;
  static const _gap = 8.0;

  double _below(Size s) =>
      s.height - padding.bottom - _margin - (anchor.bottom + _gap);
  double _above(Size s) => anchor.top - _gap - padding.top - _margin;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final s = c.biggest;
    final room = _below(s) > _above(s) ? _below(s) : _above(s);
    return BoxConstraints(
      maxWidth: (s.width - 2 * _margin).clamp(0, 400),
      // Never squeeze the card to nothing: if both sides are tight, it may
      // cover the line.
      maxHeight: room.clamp(260.0, s.height - padding.vertical - 2 * _margin),
    );
  }

  @override
  Offset getPositionForChild(Size s, Size child) {
    final x = (anchor.center.dx - child.width / 2)
        .clamp(_margin, s.width - _margin - child.width);
    final fitsBelow = child.height <= _below(s);
    final fitsAbove = child.height <= _above(s);
    final y = fitsBelow || !fitsAbove
        ? anchor.bottom + _gap
        : anchor.top - _gap - child.height;
    return Offset(
        x,
        y.clamp(padding.top + _margin,
            s.height - padding.bottom - _margin - child.height));
  }

  @override
  bool shouldRelayout(_PopoverLayout old) =>
      old.anchor != anchor || old.padding != padding;
}
