import 'package:material_ui/material_ui.dart';

import 'models/dhikr.dart';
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
    final dhikr = Dhikr(text: 'رضيت بالله رباً...', count: 3, source: 'المصدر');

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('صباح الخير', style: TextStyle(fontSize: 32)),
              const Text('ابدأ يومك بذكر الله', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              Text(
                dhikr.text,
                style: const TextStyle(fontSize: 22, fontFamily: 'Amiri'),
              ),
              Text(dhikr.countLabel),
            ],
          ),
        ),
      ),
    );
  }
}
