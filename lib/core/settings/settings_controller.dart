import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main` with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);

class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.locale,
    this.weekStart = 0,
    this.remindersOn = true,
    this.reminderHours = 24,
  });

  final bool remindersOn;

  /// How long before the due time a reminder is shown.
  final int reminderHours;

  final ThemeMode themeMode;
  final Locale locale;

  /// First day of the week in calendars: 0 = Saturday, 1 = Sunday,
  /// 2 = Monday.
  final int weekStart;

  AppSettings copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    int? weekStart,
    bool? remindersOn,
    int? reminderHours,
  }) => AppSettings(
    themeMode: themeMode ?? this.themeMode,
    locale: locale ?? this.locale,
    weekStart: weekStart ?? this.weekStart,
    remindersOn: remindersOn ?? this.remindersOn,
    reminderHours: reminderHours ?? this.reminderHours,
  );
}

class SettingsController extends Notifier<AppSettings> {
  static const _themeKey = 'theme_mode';
  static const _localeKey = 'locale';
  static const _weekStartKey = 'week_start';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    return AppSettings(
      themeMode:
          ThemeMode.values.asNameMap()[_prefs.getString(_themeKey)] ??
          ThemeMode.system,
      locale: Locale(_prefs.getString(_localeKey) ?? 'fa'),
      weekStart: _prefs.getInt(_weekStartKey) ?? 0,
      remindersOn: _prefs.getBool('reminders_on') ?? true,
      reminderHours: _prefs.getInt('reminder_hours') ?? 24,
    );
  }

  void setThemeMode(ThemeMode mode) {
    _prefs.setString(_themeKey, mode.name);
    state = state.copyWith(themeMode: mode);
  }

  void setLocale(String languageCode) {
    _prefs.setString(_localeKey, languageCode);
    state = state.copyWith(locale: Locale(languageCode));
  }

  void setRemindersOn(bool value) {
    _prefs.setBool('reminders_on', value);
    state = state.copyWith(remindersOn: value);
  }

  void setReminderHours(int hours) {
    _prefs.setInt('reminder_hours', hours);
    state = state.copyWith(reminderHours: hours);
  }

  void setWeekStart(int day) {
    _prefs.setInt(_weekStartKey, day);
    state = state.copyWith(weekStart: day);
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
