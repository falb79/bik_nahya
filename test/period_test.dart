import 'package:flutter_test/flutter_test.dart';
import 'package:bik_nahya/services/period_service.dart';

void main() {
  test('١٢ منتصف الليل = صباح', () {
    expect(PeriodService.periodAt(DateTime(2026, 12, 29, 0, 0)), 'morning');
  });

  test('١١:٥٩ الصبح = صباح', () {
    expect(PeriodService.periodAt(DateTime(2026, 12, 29, 11, 59)), 'morning');
  });

  test('١٢ الظهر = مساء', () {
    expect(PeriodService.periodAt(DateTime(2026, 12, 29, 12, 0)), 'evening');
  });

  test('١١:٥٩ بالليل = مساء', () {
    expect(PeriodService.periodAt(DateTime(2026, 12, 29, 23, 59)), 'evening');
  });
}