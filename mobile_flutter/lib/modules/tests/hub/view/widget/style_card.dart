import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/exam_styles.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// A practice format: icon, exam badge, name and what it's like.
class StyleCard extends StatelessWidget {
  const StyleCard({super.key, required this.style, required this.onTap});
  final ExamStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = style.skill.color;
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 172,
      child: Card(
        margin: const EdgeInsetsDirectional.only(end: 10, bottom: 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Icon(style.icon, color: color, size: 22),
                const Spacer(),
                if (style.badge != null)
                  _Badge(text: style.badge!, color: color),
              ]),
              const SizedBox(height: 8),
              Text(style.titleKey.trans,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(style.subtitleKey.trans,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 11.5,
                      height: 1.3)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 10.5, fontWeight: FontWeight.w800)),
      );
}
