import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Saves and loads today's progress on the phone.
class StorageService {
  // Example: progress_morning_2026-12-20
  static String _key(String period) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return 'progress_${period}_$today';
  }

  /// Saves how many times are left for each dhikr, by its id.
  static Future<void> saveProgress(
    String period,
    Map<String, int> progress,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(period), jsonEncode(progress));
  }

  /// Loads today's saved progress. Returns an empty map if nothing is saved.
  static Future<Map<String, int>> loadProgress(String period) async {
    final prefs = await SharedPreferences.getInstance();
    final text = prefs.getString(_key(period));
    if (text == null) return {};

    final data = jsonDecode(text) as Map<String, dynamic>;
    return data.map((id, value) => MapEntry(id, value as int));
  }
}