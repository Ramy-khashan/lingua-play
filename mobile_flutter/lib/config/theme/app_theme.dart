import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// LinguaPlay design tokens.
///
/// Light is "Warm Editorial": paper canvas, crisp white cards, deep ink.
/// Dark is "Cinema Immersion": obsidian canvas for video and night reading.
/// 60% calm canvas, 30% cards and type, 10% indigo/periwinkle + coral accents.
class Brand {
  // Light — Warm Editorial
  static const paper = Color(0xFFFAF9F6);
  static const card = Color(0xFFFFFFFF);
  static const indigo = Color(0xFF4F46E5);
  static const coral = Color(0xFFFF6B57);
  static const marigold = Color(0xFFFEF08A);
  static const ink = Color(0xFF18181B);
  static const slate = Color(0xFF64748B);
  static const sand = Color(0xFFE4E4E7);

  // Dark — Cinema Immersion
  static const obsidian = Color(0xFF0F1117);
  static const charcoal = Color(0xFF1A1D27);
  static const periwinkle = Color(0xFF818CF8);
  static const sunset = Color(0xFFFB7185);
  static const amberGlow = Color(0xFF854D0E);
  static const offWhite = Color(0xFFF4F4F5);
  static const ash = Color(0xFF94A3B8);
  static const slateLine = Color(0xFF272B38);

  // The logo's second bubble.
  static const gold = Color(0xFFF2B544);

  /// Typeface for foreign-language study text (books, subtitles).
  static const readingFont = 'Literata';
}

/// Theme-dependent tokens that Material's ColorScheme has no slot for.
/// Read with `Lp.of(context)`.
@immutable
class Lp extends ThemeExtension<Lp> {
  const Lp({
    required this.accent,
    required this.onAccent,
    required this.highlightBg,
    required this.highlightFg,
    required this.good,
    required this.close,
    required this.bad,
    required this.cefrBeginner,
    required this.cefrMid,
    required this.cefrMastery,
  });

  /// Coral / Sunset: microphone, voice, streaks.
  final Color accent;
  final Color onAccent;

  /// Tapped-word highlight.
  final Color highlightBg;
  final Color highlightFg;

  /// Shadowing feedback.
  final Color good;
  final Color close;
  final Color bad;

  final Color cefrBeginner;
  final Color cefrMid;
  final Color cefrMastery;

  static const light = Lp(
    accent: Brand.coral,
    onAccent: Brand.ink,
    highlightBg: Brand.marigold,
    highlightFg: Brand.ink,
    good: Color(0xFF10B981),
    close: Color(0xFFF59E0B),
    bad: Color(0xFFEF4444),
    cefrBeginner: Color(0xFF14B8A6),
    cefrMid: Brand.indigo,
    cefrMastery: Color(0xFF7C3AED),
  );

  static const dark = Lp(
    accent: Brand.sunset,
    onAccent: Brand.obsidian,
    highlightBg: Brand.amberGlow,
    highlightFg: Brand.marigold,
    good: Color(0xFF34D399),
    close: Color(0xFFFBBF24),
    bad: Color(0xFFF87171),
    cefrBeginner: Color(0xFF14B8A6),
    cefrMid: Brand.periwinkle,
    cefrMastery: Color(0xFF7C3AED),
  );

  static Lp of(BuildContext context) => Theme.of(context).extension<Lp>()!;

  /// Badge fill for a CEFR level, and a text colour that passes AA on it.
  (Color, Color) cefr(String level) => switch (level.isEmpty ? 'B' : level[0]) {
        'A' => (cefrBeginner, const Color(0xFF042F2E)),
        'C' => (cefrMastery, Colors.white),
        _ => (
            cefrMid,
            cefrMid == Brand.periwinkle ? const Color(0xFF12105A) : Colors.white
          ),
      };

  @override
  Lp copyWith() => this;

  @override
  Lp lerp(Lp? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Lp(
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      highlightBg: l(highlightBg, other.highlightBg),
      highlightFg: l(highlightFg, other.highlightFg),
      good: l(good, other.good),
      close: l(close, other.close),
      bad: l(bad, other.bad),
      cefrBeginner: l(cefrBeginner, other.cefrBeginner),
      cefrMid: l(cefrMid, other.cefrMid),
      cefrMastery: l(cefrMastery, other.cefrMastery),
    );
  }
}

const _font = 'Plex';

ThemeData buildTheme(Brightness b) {
  final light = b == Brightness.light;
  final base = ColorScheme.fromSeed(seedColor: Brand.indigo, brightness: b);
  final scheme = base.copyWith(
    primary: light ? Brand.indigo : Brand.periwinkle,
    onPrimary: light ? Colors.white : const Color(0xFF12105A),
    primaryContainer: light ? const Color(0xFFE9E8FC) : const Color(0xFF282C4D),
    onPrimaryContainer:
        light ? const Color(0xFF2E2A8F) : const Color(0xFFE0E2FF),
    secondary: light ? Brand.coral : Brand.sunset,
    onSecondary: light ? Brand.ink : Brand.obsidian,
    tertiary: light ? Brand.coral : Brand.sunset,
    surface: light ? Brand.paper : Brand.obsidian,
    onSurface: light ? Brand.ink : Brand.offWhite,
    onSurfaceVariant: light ? Brand.slate : Brand.ash,
    surfaceContainerLowest: light ? Colors.white : const Color(0xFF0B0D12),
    surfaceContainerLow: light ? Brand.card : Brand.charcoal,
    surfaceContainer: light ? const Color(0xFFF3F2EE) : const Color(0xFF1F2330),
    surfaceContainerHigh:
        light ? const Color(0xFFEEEDE8) : const Color(0xFF242836),
    surfaceContainerHighest:
        light ? const Color(0xFFE8E7E2) : const Color(0xFF2B3040),
    outline: light ? const Color(0xFFA1A1AA) : const Color(0xFF4A5063),
    outlineVariant: light ? Brand.sand : Brand.slateLine,
  );

  final text = Typography.material2021(platform: TargetPlatform.android)
      .black
      .apply(fontFamily: _font)
      .merge(const TextTheme(
        headlineMedium: TextStyle(
            fontWeight: FontWeight.w700, height: 1.25, letterSpacing: -0.2),
        headlineSmall: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, height: 1.3),
        titleMedium: TextStyle(fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(height: 1.55),
        bodyMedium: TextStyle(height: 1.5),
        labelLarge: TextStyle(fontWeight: FontWeight.w600),
      ))
      .apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface);

  final radius = BorderRadius.circular(16);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: _font,
    textTheme: text,
    scaffoldBackgroundColor: scheme.surface,
    splashFactory: InkSparkle.splashFactory,
    extensions: [light ? Lp.light : Lp.dark],
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      margin: EdgeInsets.zero,
    ),
    appBarTheme: AppBarTheme(
      centerTitle: false,
      scrolledUnderElevation: 0,
      backgroundColor: scheme.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: text.headlineSmall?.copyWith(fontSize: 22),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      elevation: 0,
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      indicatorColor: scheme.primary.withValues(alpha: light ? 0.12 : 0.22),
      indicatorShape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelTextStyle: WidgetStateProperty.resolveWith((s) => TextStyle(
            fontFamily: _font,
            fontSize: 12,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          )),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          )),
    ),
    tabBarTheme: TabBarThemeData(
      dividerColor: scheme.outlineVariant,
      labelStyle: const TextStyle(
          fontFamily: _font, fontWeight: FontWeight.w700, fontSize: 15),
      unselectedLabelStyle: const TextStyle(
          fontFamily: _font, fontWeight: FontWeight.w500, fontSize: 15),
      indicatorSize: TabBarIndicatorSize.label,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant)),
      enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.outlineVariant)),
      focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 1.6)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        textStyle: const TextStyle(
            fontFamily: _font, fontWeight: FontWeight.w700, fontSize: 15.5),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 52),
        textStyle: const TextStyle(
            fontFamily: _font, fontWeight: FontWeight.w600, fontSize: 15),
        side: BorderSide(color: scheme.outlineVariant, width: 1.2),
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 44),
        textStyle:
            const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: scheme.outlineVariant),
      backgroundColor: scheme.surfaceContainerLow,
      selectedColor: scheme.primary.withValues(alpha: light ? 0.12 : 0.25),
      labelStyle: TextStyle(
          fontFamily: _font,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface),
      showCheckmark: false,
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        textStyle:
            const TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        selectedBackgroundColor:
            scheme.primary.withValues(alpha: light ? 0.12 : 0.25),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentTextStyle: const TextStyle(fontFamily: _font, fontSize: 14.5),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.outlineVariant,
      circularTrackColor: scheme.outlineVariant,
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: radius),
      titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface),
      subtitleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 13,
          color: scheme.onSurfaceVariant,
          height: 1.4),
    ),
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}

/// Fixed semantic colours for places without a BuildContext-aware token.
/// Prefer `Lp.of(context)` in new code (it adapts to dark mode).
class AppColors {
  static const good = Color(0xFF10B981);
  static const warn = Color(0xFFF59E0B);
  static const bad = Color(0xFFEF4444);
  static const streak = Brand.coral;
}
