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
    final days = <int>[await statusOf(day)]; // نبدأ باليوم

    // نرجع لورا يوم يوم، لين نلقى يوم مو كامل
    while (true) {
      day = day.subtract(const Duration(days: 1));
      final status = await statusOf(day);
      days.insert(0, status); // نحطه في أول القائمة لأنه أقدم
      if (status < 2) break;  // انقطع، ما نحتاج نرجع أبعد
    }

    return countStreak(days);
  }

    // الأيام من الأقدم للأحدث، وآخر وحدة = اليوم
  static int countStreak(List<int> days) {
    var i = days.length - 1; // نبدأ من اليوم

    // اليوم إذا ما خلص، ما نحسبه ضدك
    if (i >= 0 && days[i] < 2) i--;

    var streak = 0;
    while (i >= 0 && days[i] == 2) {
      streak++;
      i--; // نرجع يوم لورا
    }
    return streak;
  }

    // يرجّع تاريخ الأحد اللي بداية أسبوع [day]
  static DateTime sundayOf(DateTime day) {
    final daysSinceSunday = day.weekday % 7;
    return day.subtract(Duration(days: daysSinceSunday));
  }

  // حالة أيام الأسبوع السبعة، من الأحد للسبت
  static Future<List<int>> weekStatuses() async {
    final sunday = sundayOf(DateTime.now());
    final week = <int>[];
    for (var i = 0; i < 7; i++) {
      final day = sunday.add(Duration(days: i));
      week.add(await statusOf(day));
    }
    return week;
  }

    // هل خلّص [period] (morning أو evening) في يوم [day]؟
  static Future<bool> isDone(String period, DateTime day) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('done_${period}_${_dateKey(day)}') ?? false;
  }
}