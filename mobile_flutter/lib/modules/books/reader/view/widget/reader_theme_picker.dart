import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/funcations/translation.dart';

/// Page colours as little "Aa" pages: auto, paper, sepia and night.
class ReaderThemePicker extends StatelessWidget {
  const ReaderThemePicker({super.key});

  static const order = [
    ReaderTheme.auto,
    ReaderTheme.paper,
    ReaderTheme.sepia,
    ReaderTheme.night,
  ];

  @override
  Widget build(BuildContext context) {
    final current =
        context.select((AppControllerBloc b) => b.state.settings.readerTheme);
    return Row(children: [
      for (final t in order)
        Expanded(child: _Swatch(theme: t, selected: t == current)),
    ]);
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.theme, required this.selected});
  final ReaderTheme theme;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = 'reader_theme_${theme.name}'.trans;
    // Auto shows half paper, half night.
    final left = ReaderPalette.of(
        theme == ReaderTheme.auto ? ReaderTheme.paper : theme,
        Brightness.light);
    final right = theme == ReaderTheme.auto ? ReaderPalette.night : left;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => context
            .read<AppControllerBloc>()
            .add(AppReaderStyleChanged(theme: theme)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [left.page, left.page, right.page, right.page],
                  stops: const [0, 0.5, 0.5, 1],
                ),
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outlineVariant,
                  width: selected ? 2.5 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: ExcludeSemantics(
                child: Text('Aa',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      fontFamily: Brand.readingFont,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      // Mid-tone reads on both halves of "auto".
                      color: theme == ReaderTheme.auto
                          ? ReaderPalette.night.muted
                          : left.ink,
                    )),
              ),
            ),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant,
                )),
          ]),
        ),
      ),
    );
  }
}
