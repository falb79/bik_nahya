import 'package:shared_preferences/shared_preferences.dart';

import '../models/dhikr.dart';

/// Remembers which adhkar the user chose for each period (أذكاري).
class SelectionService {
  static String _key(String period) => 'selected_$period';

  /// The ids the user chose. If they never changed anything: the core adhkar.
  static Future<Set<String>> load(String period, List<Dhikr> all) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key(period));
    if (saved == null) {
      return all.where((d) => d.isCore).map((d) => d.id).toSet();
    }
    return saved.toSet();
  }

  /// Saves the choice. At least one dhikr must stay on.
  static Future<void> save(String period, Set<String> ids) async {
    if (ids.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key(period), ids.toList());
  }

  /// «استعادة الافتراضي»: forget the choice, back to the core adhkar.
  static Future<void> reset(String period) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key(period));
  }
}
