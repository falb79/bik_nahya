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

  // 12 -> ١٢
  static String _ar(int n) {
    const digits = '٠١٢٣٤٥٦٧٨٩';
    return n.toString().split('').map((c) => digits[int.parse(c)]).join();
  }

  // يومين متتاليين / ٣ أيام متتالية / ١٢ يوماً متتالياً
  static String _days(int n) {
    if (n == 2) return 'يومين متتاليين';
    if (n <= 10) return '${_ar(n)} أيام متتالية';
    return '${_ar(n)} يوماً متتالياً';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: StreakService.currentStreak(),
      builder: (context, snapshot) {
        final streak = snapshot.data ?? 0;
        if (streak < 2) return const SizedBox.shrink(); // ما يطلع شي

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              // الدائرة: هالة شفافة، وداخلها دائرة غامقة فيها الرقم
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: AppColors.skyNight,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _ar(streak),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // النص جنب الدائرة
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _days(streak),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'إنجاز رائع 🌟 استمر على هذا الخير',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
