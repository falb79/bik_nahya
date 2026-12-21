import 'package:shared_preferences/shared_preferences.dart';

class StreakService {
  // يحوّل التاريخ لنص: '2026-12-21'
  static String _dateKey(DateTime day) =>
      day.toIso8601String().substring(0, 10);

  // ━━━ اللحظة ١: نحفظ لما تخلص فترة ━━━
  static Future<void> markDone(String period) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateKey(DateTime.now());
    await prefs.setBool('done_${period}_$today', true);
  }

  // ━━━ اللحظة ٢: حالة يوم معيّن (0 أو 1 أو 2) ━━━
  static Future<int> statusOf(DateTime day) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _dateKey(day);
    final morning = prefs.getBool('done_morning_$key') ?? false;
    final evening = prefs.getBool('done_evening_$key') ?? false;
    return (morning ? 1 : 0) + (evening ? 1 : 0);
  }

  // ━━━ اللحظة ٣: نحسب الـ streak ━━━
  static Future<int> currentStreak() async {
    var day = DateTime.now();

    // اليوم إذا ما خلص، ما نحسبه ضدك، نبدأ من أمس
    if (await statusOf(day) < 2) {
      day = day.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (await statusOf(day) == 2) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}