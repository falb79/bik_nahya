import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../models/dhikr.dart';
import '../../services/adhkar_service.dart';
import '../../services/selection_service.dart';
import '../settings/settings_screen.dart';

/// أذكاري: the user chooses which adhkar appear on the home screen.
class MyAdhkarScreen extends StatefulWidget {
  final bool isMorning; // the tab it opens on

  const MyAdhkarScreen({super.key, required this.isMorning});

  @override
  State<MyAdhkarScreen> createState() => _MyAdhkarScreenState();
}

class _MyAdhkarScreenState extends State<MyAdhkarScreen> {
  // Memory 1: which tab is open
  late String period = widget.isMorning ? 'morning' : 'evening';

  // Memory 2: all adhkar of the tab, and the ids that are on
  List<Dhikr> all = [];
  Set<String> chosen = {};

  bool get isMorning => period == 'morning';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await AdhkarService.loadAll(period);
    final ids = await SelectionService.load(period, list);
    if (!mounted) return;
    setState(() {
      all = list;
      chosen = ids;
    });
  }

  void _switchTab(String newPeriod) {
    if (newPeriod == period) return;
    setState(() => period = newPeriod);
    _load();
  }

  void _toggle(Dhikr d) {
    // The rule: at least one dhikr must stay on
    if (chosen.contains(d.id) && chosen.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يجب أن يبقى ذكر واحد على الأقل')),
      );
      return;
    }
    setState(() {
      if (chosen.contains(d.id)) {
        chosen.remove(d.id);
      } else {
        chosen.add(d.id);
      }
    });
    SelectionService.save(period, chosen);
  }

  Future<void> _reset() async {
    await SelectionService.reset(period);
    await _load();
  }

  // Arabic digits, e.g. 17 → ١٧
  String _ar(int n) =>
      n.toString().split('').map((c) => '٠١٢٣٤٥٦٧٨٩'[int.parse(c)]).join();

  // ===== Colors: light in the morning tab, dark in the evening tab =====
  Color get background => isMorning ? AppColors.cream : AppColors.nightGround;
  Color get card =>
      isMorning ? Colors.white : Colors.white.withValues(alpha: 0.07);
  Color get text => isMorning ? AppColors.ink : const Color(0xFFEEF1F6);
  Color get muted => isMorning ? AppColors.muted : const Color(0xFFAEB4CC);
  Color get accent => isMorning ? AppColors.coral : const Color(0xFF8E9CCB);
  Color get offTrack =>
      isMorning ? const Color(0xFFDCCFBF) : const Color(0xFF3A3556);

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(18),
      border: isMorning
          ? null
          : Border.all(color: Colors.white.withValues(alpha: 0.10)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _summaryCard(),
                const SizedBox(height: 14),
                for (final d in all) ...[
                  _dhikrRow(d),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Header: scene, back button, title and the two tabs =====
  Widget _header() {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isMorning
              ? const [AppColors.skyNight, Color(0xFF6A4583), AppColors.coral]
              : const [
                  AppColors.nightSkyTop,
                  AppColors.nightSkyMid,
                  AppColors.nightSkyLow,
                ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 190,
            child: CustomPaint(
              painter: MiniScenePainter(
                isMorning: isMorning,
                ground: background,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Material(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.pop(context),
                          child: const SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Icons.arrow_back_rounded,
                              color: Colors.white,
                              semanticLabel: 'رجوع',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'أذكاري',
                        style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _tabs(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _tab('morning', 'الصباح', Icons.wb_sunny_rounded),
          const SizedBox(width: 4),
          _tab('evening', 'المساء', Icons.nightlight_round),
        ],
      ),
    );
  }

  Widget _tab(String value, String label, IconData icon) {
    final selected = period == value;
    final fg = selected
        ? (isMorning ? AppColors.ink : AppColors.nightGround)
        : Colors.white;
    return Expanded(
      child: Material(
        color: selected
            ? (isMorning ? Colors.white : AppColors.moon)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => _switchTab(value),
          child: SizedBox(
            height: 44,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===== «اخترت ١٧ من ٢٣» + ring + reset =====
  Widget _summaryCard() {
    final progress = all.isEmpty ? 0.0 : chosen.length / all.length;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 6,
              strokeCap: StrokeCap.round,
              color: accent,
              backgroundColor: offTrack.withValues(alpha: 0.5),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'اخترت ${_ar(chosen.length)} من ${_ar(all.length)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: text,
                  ),
                ),
                Text(
                  'كلها من مصادر موثوقة',
                  style: TextStyle(fontSize: 12, color: muted),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _reset,
            child: Text(
              'استعادة الافتراضي',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isMorning ? const Color(0xFF9C3D2A) : AppColors.moonGlow,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== One dhikr: name, count and a switch =====
  Widget _dhikrRow(Dhikr d) {
    final on = chosen.contains(d.id);
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: on ? 1 : 0.6,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.title,
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _chip(d.countLabel),
                    ],
                  ),
                ],
              ),
            ),
            Switch(
              value: on,
              onChanged: (_) => _toggle(d),
              thumbColor: const WidgetStatePropertyAll(Colors.white),
              trackOutlineColor:
                  const WidgetStatePropertyAll(Colors.transparent),
              trackColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.selected) ? accent : offTrack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isMorning
            ? const Color(0xFFFBEADF)
            : AppColors.moonGlow.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isMorning ? const Color(0xFF9C3D2A) : AppColors.moonGlow,
        ),
      ),
    );
  }
}
