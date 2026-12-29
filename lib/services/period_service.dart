class PeriodService {
  // قبل ١٢ الظهر = صباح، ومن ١٢ الظهر = مساء
  static String periodAt(DateTime time) {
    return time.hour < 12 ? 'morning' : 'evening';
  }

  static String current() => periodAt(DateTime.now());
}