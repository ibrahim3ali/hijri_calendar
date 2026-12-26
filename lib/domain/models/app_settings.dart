import 'package:flutter/material.dart';

/// User preferences stored locally on device without any internet access.
class AppSettings {
  const AppSettings({
    this.dayOffset = 0,
    this.useArabicNumerals = true,
    this.weekStartDay = DateTime.saturday,
    this.themeMode = ThemeMode.system,
  });

  /// Manual Hijri day adjustment (-2 to +2) to match local moon sighting.
  final int dayOffset;

  /// Whether to render Eastern Arabic numerals (٠١٢٣) instead of Western (0123).
  final bool useArabicNumerals;

  /// First day of the week shown in the calendar grid (`DateTime.saturday`,
  /// `DateTime.sunday`, or `DateTime.monday`).
  final int weekStartDay;

  /// Preferred Material theme mode.
  final ThemeMode themeMode;

  AppSettings copyWith({
    int? dayOffset,
    bool? useArabicNumerals,
    int? weekStartDay,
    ThemeMode? themeMode,
  }) {
    return AppSettings(
      dayOffset: dayOffset ?? this.dayOffset,
      useArabicNumerals: useArabicNumerals ?? this.useArabicNumerals,
      weekStartDay: weekStartDay ?? this.weekStartDay,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dayOffset': dayOffset,
      'useArabicNumerals': useArabicNumerals,
      'weekStartDay': weekStartDay,
      'themeMode': themeMode.name,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawOffset = json['dayOffset'];
    final rawWeekStart = json['weekStartDay'];
    final rawTheme = json['themeMode'];

    final offset = rawOffset is int ? rawOffset.clamp(-2, 2) : 0;
    final weekStart =
        rawWeekStart is int &&
                (rawWeekStart == DateTime.saturday ||
                    rawWeekStart == DateTime.sunday ||
                    rawWeekStart == DateTime.monday)
            ? rawWeekStart
            : DateTime.saturday;

    ThemeMode mode = ThemeMode.system;
    if (rawTheme == ThemeMode.light.name) {
      mode = ThemeMode.light;
    } else if (rawTheme == ThemeMode.dark.name) {
      mode = ThemeMode.dark;
    }

    return AppSettings(
      dayOffset: offset,
      useArabicNumerals: json['useArabicNumerals'] is bool
          ? json['useArabicNumerals'] as bool
          : true,
      weekStartDay: weekStart,
      themeMode: mode,
    );
  }
}
