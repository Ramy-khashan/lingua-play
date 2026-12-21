import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:lingua_play/config/app_controller/app_controller_bloc.dart';

import 'package:lingua_play/config/theme/app_theme.dart';
import 'package:lingua_play/core/constants/app_enum.dart';

/// Page colours for the book reader, chosen for long reading:
/// no pure white or pure black (less glare and halation), warm tints to cut
/// blue light, and text contrast kept between about 10:1 and 14:1.
@immutable
class ReaderPalette {
  const ReaderPalette({
    required this.page,
    required this.ink,
    required this.muted,
    required this.rule,
    required this.mark,
    required this.onMark,
    required this.isDark,
  });

  /// Page background.
  final Color page;

  /// Body text.
  final Color ink;

  /// Running head, footer, author line.
  final Color muted;

  /// Hairlines and the progress track.
  final Color rule;

  /// Tapped word and the paragraph being read aloud.
  final Color mark;
  final Color onMark;

  final bool isDark;

  static const paper = ReaderPalette(
    page: Color(0xFFFBF8F1),
    ink: Color(0xFF2A2620),
    muted: Color(0xFF7B7164),
    rule: Color(0xFFE5DDCD),
    mark: Color(0xFFF3DF9A),
    onMark: Color(0xFF2A2620),
    isDark: false,
  );

  static const sepia = ReaderPalette(
    page: Color(0xFFF2E6CE),
    ink: Color(0xFF433628),
    muted: Color(0xFF85735D),
    rule: Color(0xFFDCCAA8),
    mark: Color(0xFFE6C97F),
    onMark: Color(0xFF2E2418),
    isDark: false,
  );

  static const night = ReaderPalette(
    page: Color(0xFF1B1A17),
    ink: Color(0xFFCFC7B8),
    muted: Color(0xFF8C8578),
    rule: Color(0xFF34312B),
    mark: Color(0xFF5C4A1C),
    onMark: Color(0xFFF4EAD3),
    isDark: true,
  );

  /// Colour of sheets opened over the page.
  Color get sheet => Color.lerp(page, ink, isDark ? 0.07 : 0.04)!;

  /// The app theme for this page's brightness, re-tinted to it.
  ThemeData get theme =>
      apply(buildTheme(isDark ? Brightness.dark : Brightness.light));

  /// The app theme re-tinted to this page, so sheets and buttons opened from
  /// the reader sit on the same paper.
  ThemeData apply(ThemeData base) {
    final scheme = base.colorScheme.copyWith(
      surface: page,
      onSurface: ink,
      onSurfaceVariant: muted,
      outlineVariant: rule,
      surfaceContainerLowest: page,
      surfaceContainerLow: sheet,
      surfaceContainer: Color.lerp(page, ink, isDark ? 0.10 : 0.06),
      surfaceContainerHigh: Color.lerp(page, ink, isDark ? 0.13 : 0.08),
      surfaceContainerHighest: Color.lerp(page, ink, isDark ? 0.16 : 0.10),
    );
    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: page,
      bottomSheetTheme: base.bottomSheetTheme.copyWith(backgroundColor: sheet),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: page,
        foregroundColor: ink,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
      ),
    );
  }

  /// The learner's page, rebuilt when the reading or app theme changes.
  /// Works from sheets too (their captured theme would be stale).
  static ReaderPalette current(BuildContext context) {
    final (mode, appMode) = context.select((AppControllerBloc b) =>
        (b.state.settings.readerTheme, b.state.settings.themeMode));
    final app = switch (appMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => MediaQuery.platformBrightnessOf(context),
    };
    return of(mode, app);
  }

  /// [ReaderTheme.auto] follows the app: paper by day, night when dark.
  static ReaderPalette of(ReaderTheme theme, Brightness app) => switch (theme) {
        ReaderTheme.paper => paper,
        ReaderTheme.sepia => sepia,
        ReaderTheme.night => night,
        ReaderTheme.auto => app == Brightness.dark ? night : paper,
      };
}
