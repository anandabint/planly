import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../providers/box_providers.dart';

/// Preferensi aplikasi yang tersimpan di box 'settings'.
class Settings {
  const Settings({
    required this.darkMode,
    required this.notifEnabled,
    required this.remindHour,
    required this.language,
  });

  /// Mode gelap aktif. Default false.
  final bool darkMode;

  /// Master notifikasi aktif. Default true.
  final bool notifEnabled;

  /// Jam pengingat hari-H (0..23). Default 8.
  final int remindHour;

  /// Kode bahasa antarmuka: 'id' (default) atau 'en'.
  final String language;

  Settings copyWith({
    bool? darkMode,
    bool? notifEnabled,
    int? remindHour,
    String? language,
  }) {
    return Settings(
      darkMode: darkMode ?? this.darkMode,
      notifEnabled: notifEnabled ?? this.notifEnabled,
      remindHour: remindHour ?? this.remindHour,
      language: language ?? this.language,
    );
  }
}

/// Membaca/menulis [Settings] ke box 'settings' dan mengeksposnya secara
/// reaktif. Setiap setter menulis ke Hive lalu memperbarui state.
class SettingsController extends Notifier<Settings> {
  static const _darkModeKey = 'darkMode';
  static const _notifEnabledKey = 'notifEnabled';
  static const _remindHourKey = 'remindHour';
  static const _languageKey = 'language';

  Box get _box => ref.read(settingsBoxProvider);

  @override
  Settings build() {
    final box = ref.read(settingsBoxProvider);
    return Settings(
      darkMode: box.get(_darkModeKey, defaultValue: false) as bool,
      notifEnabled: box.get(_notifEnabledKey, defaultValue: true) as bool,
      remindHour: box.get(_remindHourKey, defaultValue: 8) as int,
      language: box.get(_languageKey, defaultValue: 'id') as String,
    );
  }

  Future<void> setDarkMode(bool value) async {
    await _box.put(_darkModeKey, value);
    state = state.copyWith(darkMode: value);
  }

  Future<void> setNotifEnabled(bool value) async {
    await _box.put(_notifEnabledKey, value);
    state = state.copyWith(notifEnabled: value);
  }

  Future<void> setRemindHour(int value) async {
    await _box.put(_remindHourKey, value);
    state = state.copyWith(remindHour: value);
  }

  Future<void> setLanguage(String value) async {
    await _box.put(_languageKey, value);
    state = state.copyWith(language: value);
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, Settings>(SettingsController.new);
