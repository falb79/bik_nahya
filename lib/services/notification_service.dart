import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Daily reminders for the morning and evening adhkar.
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  // Default times, in minutes after midnight
  static const defaultMinutes = {'morning': 6 * 60, 'evening': 16 * 60};

  // Each reminder has its own id, so we can cancel one without the other
  static const _ids = {'morning': 1, 'evening': 2};

  static const _titles = {
    'morning': 'أذكار الصباح ☀️',
    'evening': 'أذكار المساء 🌙',
  };
  static const _bodies = {
    'morning': 'ابدأ يومك بذكر الله',
    'evening': 'اختم يومك بذكر الله',
  };

  // ===== Pure functions (tested in notification_time_test.dart) =====

  /// Morning: from 12:00 midnight to before 12:00 noon.
  /// Evening: from 12:00 noon to before midnight. Same as the counting windows.
  static bool isAllowed(String period, int minutes) {
    if (period == 'morning') return minutes >= 0 && minutes < 12 * 60;
    return minutes >= 12 * 60 && minutes < 24 * 60;
  }

  /// 360 → "٦:٠٠ ص"   ·   990 → "٤:٣٠ م"
  static String label(int minutes) {
    final h24 = minutes ~/ 60;
    final m = minutes % 60;
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    final suffix = h24 < 12 ? 'ص' : 'م';
    final text = '$h12:${m.toString().padLeft(2, '0')} $suffix';
    return text.replaceAllMapped(
      RegExp('[0-9]'),
      (d) => '٠١٢٣٤٥٦٧٨٩'[int.parse(d[0]!)],
    );
  }

  // ===== Setup =====

  static Future<void> init() async {
    try {
      // The phone's time zone, so "6:00" means 6:00 where the user lives
      tz.initializeTimeZones();
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      // Unknown zone name: keep going, times may be off on this device only
    }

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          windows: WindowsInitializationSettings(
            appName: 'بك نحيا',
            appUserModelId: 'com.biknahya.bik_nahya',
            guid: '6f1c2a8e-4b7d-4e3a-9c51-2d8f0b7a3e64',
          ),
        ),
      );
    } catch (_) {
      // Notifications failing must never stop the app from opening
    }
  }

  /// Android 13+ asks the user once. Older phones allow it by default.
  static Future<void> requestPermission() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  // ===== Saved settings =====

  static Future<bool> isOn(String period) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('notify_$period') ?? true;
  }

  static Future<int> minutesOf(String period) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('notify_${period}_time') ?? defaultMinutes[period]!;
  }

  static Future<void> setOn(String period, bool on) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_$period', on);
    await schedule(period);
  }

  static Future<void> setMinutes(String period, int minutes) async {
    if (!isAllowed(period, minutes)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('notify_${period}_time', minutes);
    await schedule(period);
  }

  // ===== Scheduling =====

  static Future<void> scheduleAll() async {
    await schedule('morning');
    await schedule('evening');
  }

  /// Cancels the old reminder, then sets a new one if it is on.
  static Future<void> schedule(String period) async {
    try {
      final id = _ids[period]!;
      await _plugin.cancel(id: id);
      if (!await isOn(period)) return;

      final minutes = await minutesOf(period);
      await _plugin.zonedSchedule(
        id: id,
        title: _titles[period],
        body: _bodies[period],
        scheduledDate: _next(minutes),
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_adhkar',
            'تنبيهات الأذكار',
            channelDescription: 'تنبيه أذكار الصباح والمساء',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        // Not exact: may come a few minutes late, but needs no special
        // permission from Google Play
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        // Repeat every day at the same time
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  /// The next time the clock shows [minutes]: today, or tomorrow if passed.
  static tz.TZDateTime _next(int minutes) {
    final now = tz.TZDateTime.now(tz.local);
    var date = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutes ~/ 60,
      minutes % 60,
    );
    if (date.isBefore(now)) date = date.add(const Duration(days: 1));
    return date;
  }
}
