import 'package:flutter_test/flutter_test.dart';
import 'package:bik_nahya/services/streak_service.dart';

void main() {
  test('أ: خمس أيام كاملة، واليوم لسه', () {
    expect(StreakService.countStreak([2, 2, 2, 2, 2, 0]), 5);
  });

  test('ب: يوم فاضي في النص', () {
    expect(StreakService.countStreak([2, 2, 0, 2, 2, 0]), 2);
  });
  

  test('ج: نص يوم ثم فاضي', () {
    expect(StreakService.countStreak([2, 1, 0, 2, 2, 0]), 2);
  });

  test('د: خلّصت اليوم بعد', () {
    expect(StreakService.countStreak([2,2,2,2,2,2]), 6);
  });



    test('مستخدم جديد، اليوم لسه ما قرأ', () {
    expect(StreakService.countStreak([0]), 0);
  });

  test('مستخدم جديد، خلّص الصباح والمساء من أول يوم', () {
    expect(StreakService.countStreak([2]), 1);
  });

  test('ما فيه أيام أبداً', () {
    expect(StreakService.countStreak([]), 0);
  });

  test('ما قرأ ولا مرة', () {
    expect(StreakService.countStreak([0, 0, 0, 0, 0]), 0);
  });

    test('الأحد لأي يوم في الأسبوع', () {
    final wednesday = DateTime(2026, 12, 23); // اليوم الأربعاء
    expect(StreakService.sundayOf(wednesday), DateTime(2026, 12, 20));
  });

  test('الأحد نفسه يرجع نفسه', () {
    final sunday = DateTime(2026, 12, 20);
    expect(StreakService.sundayOf(sunday), sunday);
  });
}