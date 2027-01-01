import 'package:hijri/hijri_calendar.dart';

/// Today's date in Arabic: Gregorian and Hijri (Umm al-Qura).
class ArabicDate {
  // DateTime.weekday: Monday = 1 ... Sunday = 7
  static const _days = [
    'الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];

  static const _months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];

  static const _hijriMonths = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];

  // 12 -> ١٢
  static String _arabicDigits(int n) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  // الأربعاء ٣٠ ديسمبر
  static String gregorian(DateTime d) {
    return '${_days[d.weekday - 1]} ${_arabicDigits(d.day)} ${_months[d.month - 1]}';
  }

  // ٢٠ رجب
  static String hijri(DateTime d) {
    final h = HijriCalendar.fromDate(d);
    return '${_arabicDigits(h.hDay)} ${_hijriMonths[h.hMonth - 1]}';
  }

  // الأربعاء ٣٠ ديسمبر · ٢٠ رجب
  static String today() {
    final now = DateTime.now();
    return '${gregorian(now)} · ${hijri(now)}';
  }
}
