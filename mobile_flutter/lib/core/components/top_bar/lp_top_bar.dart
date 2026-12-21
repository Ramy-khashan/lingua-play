import 'package:flutter/material.dart';

import 'package:lingua_play/core/components/top_bar/lp_wordmark.dart';
import 'package:lingua_play/core/components/top_bar/my_level_badge.dart';
import 'package:lingua_play/core/components/top_bar/theme_toggle.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';

export 'package:lingua_play/core/components/top_bar/cefr_badge.dart';
export 'package:lingua_play/core/components/top_bar/lp_wordmark.dart';
export 'package:lingua_play/core/components/top_bar/my_level_badge.dart';
export 'package:lingua_play/core/components/top_bar/theme_toggle.dart';

/// Top bar used across the app: back (when there is somewhere to go),
/// the wordmark with the screen's name under it, a theme toggle, the CEFR
/// pill, and an optional lesson/chapter progress line.
class LpTopBar extends StatelessWidget implements PreferredSizeWidget {
  const LpTopBar({
    super.key,
    this.subtitle,
    this.subtitleLtr = false,
    this.actions = const [],
    this.progress,
    this.bottom,
  });

  /// Screen name or the book/video title.
  final String? subtitle;
  final bool subtitleLtr;
  final List<Widget> actions;

  /// 0..1 — chapter or lesson progress.
  final double? progress;
  final PreferredSizeWidget? bottom;

  @override
  Size get preferredSize => Size.fromHeight(
      64 + (progress != null ? 4 : 0) + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      toolbarHeight: 64,
      // Per-route and reactive (Navigator.canPop is neither, so a tab rebuilt
      // while another screen is pushed would keep the wrong spacing).
      titleSpacing:
          (ModalRoute.of(context)?.impliesAppBarDismissal ?? false) ? 0 : 16,
      title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const LpWordmark(size: 18),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: subtitleLtr ? TextDirection.ltr : null,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant),
                ),
              ),
          ]),
      actions: [
        ...actions,
        const ThemeToggle(),
        const Padding(
          padding: EdgeInsetsDirectional.only(end: 14, start: 2),
          child: Center(child: MyLevelBadge()),
        ),
      ],
      bottom: progress == null && bottom == null
          ? null
          : PreferredSize(
              preferredSize: Size.fromHeight((progress != null ? 4 : 0) +
                  (bottom?.preferredSize.height ?? 0)),
              child: Column(children: [
                if (progress != null)
                  Semantics(
                    label: AppStrings.progressLabel
                        .transNamed({'pct': '${(progress! * 100).round()}'}),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: progress!.clamp(0.0, 1.0)),
                      duration: const Duration(milliseconds: 300),
                      builder: (_, v, __) =>
                          LinearProgressIndicator(value: v, minHeight: 4),
                    ),
                  ),
                if (bottom != null) bottom!,
              ]),
            ),
    );
  }
}
