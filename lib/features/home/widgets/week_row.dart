import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../services/streak_service.dart';
import 'day_circle.dart';

class WeekRow extends StatelessWidget {
  const WeekRow({super.key});

  static const _names = ['أحد', 'إثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت'];

  // نجيب لكل يوم: الصباح خالص؟ والمساء خالص؟
  Future<List<List<bool>>> _load() async {
    final sunday = StreakService.sundayOf(DateTime.now());
    final week = <List<bool>>[];
    for (var i = 0; i < 7; i++) {
      final day = sunday.add(Duration(days: i));
      week.add([
        await StreakService.isDone('morning', day),
        await StreakService.isDone('evening', day),
      ]);
    }
    return week;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<List<bool>>>(
      future: _load(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox(height: 56);
        final week = snapshot.data!;

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 7; i++)
              Column(
                children: [
                  SizedBox(
                    width: 30,
                    height: 30,
                    child: CustomPaint(
                      painter: DayCirclePainter(
                        morningDone: week[i][0],
                        eveningDone: week[i][1],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _names[i],
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
  
}

class StreakMessage extends StatelessWidget {
  const StreakMessage({super.key});

  // يومين / ٣ أيام / ١١ يوماً
  static String _days(int n) {
    if (n == 2) return 'يومين';
    if (n <= 10) return '$n أيام';
    return '$n يوماً';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: StreakService.currentStreak(),
      builder: (context, snapshot) {
        final streak = snapshot.data ?? 0;
        if (streak < 2) return const SizedBox.shrink(); // ما يطلع شي

        return Text(
          'إنجاز رائع 🌟 تقرأ بشكل متواصل منذ ${_days(streak)}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.plum,
          ),
        );
      },
    );
  }
}