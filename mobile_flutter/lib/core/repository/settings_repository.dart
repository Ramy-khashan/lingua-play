import 'dart:async';

import 'package:flutter/material.dart';

import 'package:lingua_play/core/constants/app_enum.dart';
import 'package:lingua_play/core/constants/languages.dart';
import 'package:lingua_play/core/constants/storage_key.dart';
import 'package:lingua_play/core/funcations/preference_utils.dart';
import 'package:lingua_play/core/repository/models/app_settings.dart';

/// The learner's preferences, saved on the phone. One instance (get_it);
/// [changes] lets every listener follow updates.
class SettingsRepository {
  SettingsRepository(this._prefs) : _current = _load(_prefs);

  final PreferenceUtils _prefs;
  AppSettings _current;
  final _changes = StreamController<AppSettings>.broadcast();

  AppSettings get current => _current;
  Stream<AppSettings> get changes => _changes.stream;

  static AppSettings _load(PreferenceUtils p) {
    final lang =
        LearningLanguage.fromCode(p.getString(StorageKeys.learningLanguage));
    return AppSettings(
      lang: lang.isEnabled ? lang : LearningLanguage.en,
      level: p.getString(StorageKeys.level) ?? 'B1',
      dailyGoalXp: p.getInt(StorageKeys.dailyGoal) ?? 50,
      ttsRate: p.getDouble(StorageKeys.ttsRate) ?? 0.45,
      themeMode: ThemeMode.values[p.getInt(StorageKeys.themeMode) ?? 0],
      subtitleMode:
          SubtitleMode.values[p.getInt(StorageKeys.subtitleMode) ?? 0],
      readerFontSize: p.getDouble(StorageKeys.readerFontSize) ?? 19,
      readerLineHeight: p.getDouble(StorageKeys.readerLineHeight) ?? 1.75,
      readerTheme: ReaderTheme
          .values[p.getInt(StorageKeys.readerTheme) ?? ReaderTheme.auto.index],
      readerMargins: p.getDouble(StorageKeys.readerMargins) ?? 24,
      readerBrightness: p.getDouble(StorageKeys.readerBrightness) ?? 1,
      autoPause: p.getBool(StorageKeys.autoPause) ?? false,
      native: NativeLanguage.fromCode(p.getString(StorageKeys.nativeLanguage)),
      onboarded: p.getString(StorageKeys.nativeLanguage) != null,
    );
  }

  void _emit(AppSettings next) {
    _current = next;
    _changes.add(next);
  }

  void setNative(NativeLanguage v) {
    _prefs.setString(StorageKeys.nativeLanguage, v.code);
    _emit(_current.copyWith(native: v, onboarded: true));
  }

  void setLang(LearningLanguage v) {
    if (!v.isEnabled) return;
    _prefs.setString(StorageKeys.learningLanguage, v.code);
    _emit(_current.copyWith(lang: v));
  }

  void setLevel(String v) {
    _prefs.setString(StorageKeys.level, v);
    _emit(_current.copyWith(level: v));
  }

  void setGoal(int v) {
    _prefs.setInt(StorageKeys.dailyGoal, v);
    _emit(_current.copyWith(dailyGoalXp: v));
  }

  void setTtsRate(double v) {
    _prefs.setDouble(StorageKeys.ttsRate, v);
    _emit(_current.copyWith(ttsRate: v));
  }

  void setTheme(ThemeMode v) {
    _prefs.setInt(StorageKeys.themeMode, v.index);
    _emit(_current.copyWith(themeMode: v));
  }

  void setSubtitleMode(SubtitleMode v) {
    _prefs.setInt(StorageKeys.subtitleMode, v.index);
    _emit(_current.copyWith(subtitleMode: v));
  }

  void setFont(double v) {
    _prefs.setDouble(StorageKeys.readerFontSize, v);
    _emit(_current.copyWith(readerFontSize: v));
  }

  void setReaderLineHeight(double v) {
    _prefs.setDouble(StorageKeys.readerLineHeight, v);
    _emit(_current.copyWith(readerLineHeight: v));
  }

  void setReaderTheme(ReaderTheme v) {
    _prefs.setInt(StorageKeys.readerTheme, v.index);
    _emit(_current.copyWith(readerTheme: v));
  }

  void setReaderMargins(double v) {
    _prefs.setDouble(StorageKeys.readerMargins, v);
    _emit(_current.copyWith(readerMargins: v));
  }

  void setReaderBrightness(double v) {
    _prefs.setDouble(StorageKeys.readerBrightness, v);
    _emit(_current.copyWith(readerBrightness: v));
  }

  void setAutoPause(bool v) {
    _prefs.setBool(StorageKeys.autoPause, v);
    _emit(_current.copyWith(autoPause: v));
  }
}
