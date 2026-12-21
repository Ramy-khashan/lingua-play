import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';

class AppSettings extends Equatable {
  const AppSettings({
    this.lang = LearningLanguage.en,
    this.level = 'B1',
    this.dailyGoalXp = 50,
    this.ttsRate = 0.45,
    this.themeMode = ThemeMode.system,
    this.subtitleMode = SubtitleMode.target,
    this.readerFontSize = 19,
    this.readerLineHeight = 1.75,
    this.readerTheme = ReaderTheme.auto,
    this.readerMargins = 24,
    this.readerBrightness = 1,
    this.autoPause = false,
    this.native = NativeLanguage.ar,
    this.onboarded = true,
  });

  /// The learner's mother tongue (translations go into it).
  final NativeLanguage native;

  /// Picked native + learning language on first launch.
  final bool onboarded;

  final LearningLanguage lang;
  final String level;
  final int dailyGoalXp;
  final double ttsRate;
  final ThemeMode themeMode;
  final SubtitleMode subtitleMode;
  final double readerFontSize;
  final double readerLineHeight;
  final ReaderTheme readerTheme;
  final double readerMargins;

  /// 0.2..1: dims the page inside the app (below the phone's own minimum).
  final double readerBrightness;
  final bool autoPause;

  AppSettings copyWith({
    LearningLanguage? lang,
    String? level,
    int? dailyGoalXp,
    double? ttsRate,
    ThemeMode? themeMode,
    SubtitleMode? subtitleMode,
    double? readerFontSize,
    double? readerLineHeight,
    ReaderTheme? readerTheme,
    double? readerMargins,
    double? readerBrightness,
    bool? autoPause,
    NativeLanguage? native,
    bool? onboarded,
  }) =>
      AppSettings(
        lang: lang ?? this.lang,
        level: level ?? this.level,
        dailyGoalXp: dailyGoalXp ?? this.dailyGoalXp,
        ttsRate: ttsRate ?? this.ttsRate,
        themeMode: themeMode ?? this.themeMode,
        subtitleMode: subtitleMode ?? this.subtitleMode,
        readerFontSize: readerFontSize ?? this.readerFontSize,
        readerLineHeight: readerLineHeight ?? this.readerLineHeight,
        readerTheme: readerTheme ?? this.readerTheme,
        readerMargins: readerMargins ?? this.readerMargins,
        readerBrightness: readerBrightness ?? this.readerBrightness,
        autoPause: autoPause ?? this.autoPause,
        native: native ?? this.native,
        onboarded: onboarded ?? this.onboarded,
      );

  @override
  List<Object?> get props => [
        native,
        onboarded,
        lang,
        level,
        dailyGoalXp,
        ttsRate,
        themeMode,
        subtitleMode,
        readerFontSize,
        readerLineHeight,
        readerTheme,
        readerMargins,
        readerBrightness,
        autoPause,
      ];
}
