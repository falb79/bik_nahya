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
import 'core/utils/arabic_date.dart';
import 'features/settings/settings_screen.dart';
import 'services/notification_service.dart';
import 'services/font_size_service.dart';

void main() async {
  // Needed before using plugins in main()
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.scheduleAll();
  await FontSizeService.load();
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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Memory 1: morning or evening. Starts from the clock, the button flips it
  String period = PeriodService.current();

  // Memory 2: the adhkar of this period (loaded once, not on every rebuild)
  late Future<List<Dhikr>> adhkarFuture = AdhkarService.load(period);

  // Memory 3: goes up when a period is completed, so the week row reads again
  int refresh = 0;

  // Memory 4: goes up when we come back from settings, so the list rebuilds
  int listVersion = 0;

  bool get isMorning => period == 'morning';

  @override
  void initState() {
    super.initState();
    // Android 13+: ask once for permission to show notifications
    NotificationService.requestPermission();
  }

  // The moon/sun button: switch to the other period of the same day
  void _togglePeriod() {
    setState(() {
      period = isMorning ? 'evening' : 'morning';
      adhkarFuture = AdhkarService.load(period);
    });
  }

  // Called by AdhkarTimeline when all adhkar of the period are done
  void _onCompleted() {
    setState(() => refresh++);
  }

  // Opens the settings screen on top of the home screen
  // When the user comes back, reload the list (they may have changed أذكاري)
  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(isMorning: isMorning),
      ),
    );
    setState(() {
      adhkarFuture = AdhkarService.load(period);
      listVersion++;
    });
  }

  @override
  Widget build(BuildContext context) {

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
                          // Top row: date chip and the moon/sun button
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            child: Text(
                              ArabicDate.today(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),

                          // The two buttons: moon/sun and settings
                          Row(
                            children: [
                          // Moon in the morning (go to evening),
                          // sun in the evening (go to morning)
                          Material(
                            color: isMorning
                                ? const Color(0xFF2E2A63)
                                : AppColors.sun,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _togglePeriod,
                              child: SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  isMorning
                                      ? Icons.nightlight_round
                                      : Icons.wb_sunny_rounded,
                                  color: isMorning
                                      ? AppColors.moon
                                      : AppColors.coral,
                                  semanticLabel: isMorning
                                      ? 'التبديل إلى أذكار المساء'
                                      : 'التبديل إلى أذكار الصباح',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),

                          // Settings button: glass, like the date chip
                          Material(
                            color: Colors.white.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _openSettings,
                              child: const SizedBox(
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.settings_rounded,
                                  color: Colors.white,
                                  semanticLabel: 'الإعدادات',
                                ),
                              ),
                            ),
                          ),
                            ],
                          ),
                            ],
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
                            child: Column(
                              children: [
                                // The key changes when a period is completed,
                                // so these two read the saved days again
                                // Streak circle on top (only from 2 days), then the week
                                StreakMessage(key: ValueKey('streak$refresh')),
                                WeekRow(key: ValueKey('week$refresh')),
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
              future: adhkarFuture,
              builder: (context, snapshot) {
                // Something went wrong while reading the file
                if (snapshot.hasError) {
                  return Text('خطأ: ${snapshot.error}');
                }

                // Still loading (also right after switching period,
                // so we never show the old list with the new period)
                if (snapshot.connectionState != ConnectionState.done ||
                    !snapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  );
                }

                // Loaded: show every dhikr
                final adhkar = snapshot.data!;
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: AdhkarTimeline(
                    // A new key per period: the timeline starts fresh
                    key: ValueKey('$period$listVersion'),
                    adhkar: adhkar,
                    period: period,
                    onCompleted: _onCompleted,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
