import 'package:material_ui/material_ui.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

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
    return Scaffold(
      body: Container(
        height: 620,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              // skyNight، skyPurple، skyMauve، coral، peach
              AppColors.skyNight,
              AppColors.skyPurple,
              AppColors.skyMauve,
              AppColors.coral,
              AppColors.peach,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✏️ تمرين 3: شريط التاريخ الزجاجي
                Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius:BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.25))
                ),
                  child: const Text(
                    'السبت ١٢ ديسمبر',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
                const SizedBox(height: 24),

                // ✏️ تمرين 2: خلي النصين بلون أبيض
                const Text('صباح الخير', style: TextStyle(fontSize: 32,color: Colors.white)),
                const Text(
                  'ابدأ يومك بذكر الله',
                  style: TextStyle(fontSize: 16,color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
