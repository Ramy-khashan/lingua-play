import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';
import 'package:lingua_play/config/theme/reader_palette.dart';
import 'package:lingua_play/core/constants/app_icons.dart';
import 'package:lingua_play/core/constants/app_strings.dart';
import 'package:lingua_play/core/funcations/translation.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_choice_row.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_slider_row.dart';
import 'package:lingua_play/modules/books/reader/view/widget/reader_theme_picker.dart';

/// Reading comfort: page colour, brightness, text size, line spacing and
/// margins. The page behind updates live.
Future<void> showReaderStyleSheet(BuildContext context) => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // The sheet paints itself so it follows a new page colour at once.
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      // Light dimming only: the learner is judging the page behind.
      barrierColor: Colors.black.withValues(alpha: 0.08),
      builder: (_) => const ReaderStyleSheet(),
    );

class ReaderStyleSheet extends StatelessWidget {
  const ReaderStyleSheet({super.key});

  static const lineHeights = [1.5, 1.75, 2.0];
  static const margins = [12.0, 24.0, 40.0];

  @override
  Widget build(BuildContext context) {
    final s = context.select((AppControllerBloc b) => b.state.settings);
    final bloc = context.read<AppControllerBloc>();
    final palette = ReaderPalette.current(context);
    return Theme(
      data: palette.theme,
      child: _SheetBody(
        color: palette.sheet,
        children: [
          const _SheetTitle(),
          const SizedBox(height: 16),
          const ReaderThemePicker(),
          const SizedBox(height: 12),
          ReaderSliderRow(
            label: AppStrings.readerBrightness.trans,
            start: const Icon(AppIcons.sunDim, size: 20),
            end: const Icon(AppIcons.sun, size: 24),
            value: s.readerBrightness,
            min: 0.2,
            max: 1,
            onChanged: (v) => bloc.add(AppReaderStyleChanged(brightness: v)),
          ),
          ReaderSliderRow(
            label: AppStrings.readerTextSize.trans,
            start: const Text('A', style: TextStyle(fontSize: 14)),
            end: const Text('A', style: TextStyle(fontSize: 22)),
            value: s.readerFontSize,
            min: 14,
            max: 30,
            divisions: 16,
            onChanged: (v) => bloc.add(AppReaderStyleChanged(fontSize: v)),
          ),
          const SizedBox(height: 4),
          ReaderChoiceRow<double>(
            label: AppStrings.readerLineSpacing.trans,
            values: lineHeights,
            labels: [
              AppStrings.readerTight.trans,
              AppStrings.readerNormal.trans,
              AppStrings.readerLoose.trans,
            ],
            selected: _nearest(lineHeights, s.readerLineHeight),
            onSelected: (v) => bloc.add(AppReaderStyleChanged(lineHeight: v)),
          ),
          const SizedBox(height: 16),
          ReaderChoiceRow<double>(
            label: AppStrings.readerMargins.trans,
            values: margins,
            labels: [
              AppStrings.readerNarrow.trans,
              AppStrings.readerMedium.trans,
              AppStrings.readerWide.trans,
            ],
            selected: _nearest(margins, s.readerMargins),
            onSelected: (v) => bloc.add(AppReaderStyleChanged(margins: v)),
          ),
        ],
      ),
    );
  }

  static double _nearest(List<double> options, double v) =>
      options.reduce((a, b) => (a - v).abs() <= (b - v).abs() ? a : b);
}

/// Rounded sheet in the page's colour with a drag handle.
class _SheetBody extends StatelessWidget {
  const _SheetBody({required this.color, required this.children});
  final Color color;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 14),
                      width: 32,
                      height: 4,
                      decoration: BoxDecoration(
                        color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  const _SheetTitle();

  @override
  Widget build(BuildContext context) => Text(AppStrings.readerStyle.trans,
      style: Theme.of(context)
          .textTheme
          .titleMedium
          ?.copyWith(fontWeight: FontWeight.w700));
}
