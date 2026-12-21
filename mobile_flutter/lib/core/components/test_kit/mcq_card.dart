import 'package:flutter/material.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/components/test_kit/ltr_text.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/core/repository/models/assessment.dart';

/// One multiple-choice question. With [reveal] it shows right/wrong and
/// the note after answering; otherwise it just reports the pick.
class McqCard extends StatefulWidget {
  const McqCard({
    super.key,
    required this.item,
    required this.onAnswered,
    this.reveal = false,
    this.dense = false,
    this.initial,
  });

  final McqItem item;
  final int? initial;
  final void Function(int picked) onAnswered;
  final bool reveal;
  final bool dense;

  @override
  State<McqCard> createState() => _McqCardState();
}

class _McqCardState extends State<McqCard> {
  late int? _picked = widget.initial;

  @override
  void didUpdateWidget(covariant McqCard old) {
    super.didUpdateWidget(old);
    if (old.item.id != widget.item.id) _picked = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final q = widget.item;
    // Notes are written in Arabic (shared by everyone in the question bank).
    final note = locale(context).languageCode == 'ar' ? q.explainAr ?? '' : '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LtrText(q.prompt,
          style: TextStyle(
              fontFamily: Brand.readingFont,
              fontSize: widget.dense ? 17 : 19.5,
              fontWeight: FontWeight.w600,
              height: 1.45)),
      SizedBox(height: widget.dense ? 10 : 18),
      for (var i = 0; i < q.options.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _OptionTile(
            index: i,
            text: q.options[i],
            picked: _picked,
            answer: q.answer,
            reveal: widget.reveal,
            dense: widget.dense,
            onTap: _picked != null
                ? null
                : () {
                    setState(() => _picked = i);
                    widget.onAnswered(i);
                  },
          ),
        ),
      if (widget.reveal && _picked != null && note.isNotEmpty) _Note(note),
    ]);
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.index,
    required this.text,
    required this.picked,
    required this.answer,
    required this.reveal,
    required this.dense,
    required this.onTap,
  });
  final int index;
  final String text;
  final int? picked;
  final int answer;
  final bool reveal;
  final bool dense;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isPicked = picked == index;
    Color? bg;
    var border = scheme.outlineVariant;
    IconData? icon;
    if (picked != null && reveal) {
      if (index == answer) {
        bg = AppColors.good.withValues(alpha: 0.12);
        border = AppColors.good;
        icon = AppIcons.checkCircleFill;
      } else if (isPicked) {
        bg = AppColors.bad.withValues(alpha: 0.1);
        border = AppColors.bad;
        icon = AppIcons.xCircleFill;
      }
    } else if (isPicked) {
      bg = scheme.primaryContainer;
      border = scheme.primary;
    }
    return Material(
      color: bg ?? Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
            color: border, width: isPicked || icon != null ? 1.6 : 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 11 : 14),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Row(children: [
              Text('${String.fromCharCode(65 + index)}.  ',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurfaceVariant)),
              Expanded(child: Text(text, style: const TextStyle(fontSize: 16))),
              if (icon != null) Icon(icon, color: border, size: 20),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(AppIcons.lightbulbFill, size: 18, color: scheme.tertiary),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ]),
    );
  }
}
