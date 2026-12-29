import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'features/home/widgets/sunrise_scene.dart';
import 'features/home/widgets/night_scene.dart';
import 'models/dhikr.dart';
import 'services/adhkar_service.dart';
import 'features/home/widgets/adhkar_timeline.dart';
import 'features/home/widgets/week_row.dart';
import 'services/period_service.dart';

void main() {
  runApp(const BikNahyaApp());
}

// This is the main application widget.
//Stateless means it is immutable, meaning that once it is built, it cannot change its state. It is used for widgets that do not require any mutable state.
class BikNahyaApp extends StatelessWidget {
  const BikNahyaApp({super.key}); // constructor

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Morning or evening, decided by the clock
    final period = PeriodService.current();
    final isMorning = period == 'morning';

    return Scaffold(
      // The whole page scrolls down
      backgroundColor: isMorning ? AppColors.sand : AppColors.nightGround,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ===== Header: sky, scene and greeting =====
            Container(
              height: 620,
              width: double.infinity,
              // Sky gradient: sunrise in the morning, night in the evening
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: isMorning
                      ? const [
                          AppColors.skyNight,
                          AppColors.skyPurple,
                          AppColors.skyMauve,
                          AppColors.coral,
                          AppColors.peach,
                        ]
                      : const [
                          AppColors.nightSkyTop,
                          AppColors.nightSkyMid,
                          AppColors.nightSkyLow,
                        ],
                ),
              ),
              // Layers: the scene at the back, the content on top
              child: Stack(
                children: [
                  // Layer 1: the scene (sunrise at the bottom, or the whole night sky)
                  if (isMorning)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 220,
                      child: SunriseScene(),
                    )
                  else
                    const Positioned.fill(child: NightScene()),

                  // Layer 2: date and greeting
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Glass date chip
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                            ),
                            child: const Text(
                              'السبت ١٢ ديسمبر',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Greeting
                          Text(
                            isMorning ? 'صباح الخير' : 'مساء الخير',
                            style: const TextStyle(
                              fontSize: 32,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            isMorning
                                ? 'ابدأ يومك بذكر الله'
                                : 'اختم يومك بذكر الله',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.25),
                              ),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: const Column(
                              // ← هنا الـ Column اللي يجمعهم
                              children: [
                                WeekRow(),
                                SizedBox(height: 12),
                                StreakMessage(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===== Adhkar of the current period, loaded from the JSON file =====
            FutureBuilder<List<Dhikr>>(
              future: AdhkarService.load(period),
              builder: (context, snapshot) {
                // Something went wrong while reading the file
                if (snapshot.hasError) {
                  return Text('خطأ: ${snapshot.error}');
                }

                // Still loading
                if (!snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  );
                }

                // Loaded: show every dhikr
                final adhkar = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: AdhkarTimeline(adhkar: adhkar, period: period),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
