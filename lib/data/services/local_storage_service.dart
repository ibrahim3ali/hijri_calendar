import 'dart:convert';

import 'package:hijri_calendar/domain/models/app_settings.dart';
import 'package:hijri_calendar/domain/models/user_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stateless wrapper around [SharedPreferences] for 100% offline persistence.
class LocalStorageService {
  static const String _settingsKey = 'hijri_app_settings_v1';
  static const String _eventsKey = 'hijri_user_events_v1';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
    } catch (_) {
      // Return defaults if stored payload is corrupted.
    }
    return const AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<UserEvent>> loadUserEvents() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_eventsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(UserEvent.fromJson)
            .where((e) => e.id.isNotEmpty && e.title.trim().isNotEmpty)
            .toList();
      }
    } catch (_) {
      // Return empty list if stored payload is corrupted.
    }
    return [];
  }

  Future<void> saveUserEvents(List<UserEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = events.map((e) => e.toJson()).toList();
    await prefs.setString(_eventsKey, jsonEncode(payload));
  }
}
