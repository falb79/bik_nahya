import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../my_adhkar/my_adhkar_screen.dart';
import '../../services/notification_service.dart';
import 'widgets/time_wheel_sheet.dart';
import '../../services/font_size_service.dart';

/// The settings screen. Its colors follow the period shown on the home screen.
class SettingsScreen extends StatefulWidget {
  final bool isMorning;

  const SettingsScreen({super.key, required this.isMorning});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Memory 1: the two notification switches (morning, evening)
  List<bool> notifications = [true, true];

  // Memory 1b: the reminder times, in minutes after midnight
  List<int> times = [
    NotificationService.defaultMinutes['morning']!,
    NotificationService.defaultMinutes['evening']!,
  ];

  static const periods = ['morning', 'evening'];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final m = await NotificationService.isOn('morning');
    final e = await NotificationService.isOn('evening');
    final mt = await NotificationService.minutesOf('morning');
    final et = await NotificationService.minutesOf('evening');
    if (!mounted) return;
    setState(() {
      notifications[0] = m;
      notifications[1] = e;
      times = [mt, et];
    });
  }

  void _setNotification(int i, bool on) {
    setState(() => notifications[i] = on);
    NotificationService.setOn(periods[i], on);
  }

  // Opens the time wheel. It only shows allowed times for that period
  Future<void> _pickTime(int i) async {
    final minutes = await showTimeWheelSheet(
      context: context,
      isMorning: i == 0,
      darkTheme: !isMorning,
      initialMinutes: times[i],
    );
    if (minutes == null || !mounted) return; // closed without choosing

    setState(() => times[i] = minutes);
    await NotificationService.setMinutes(periods[i], minutes);
  }

  // Memory 2: font size of the adhkar (saved, starts from the saved value)
  double fontSize = FontSizeService.size.value;

  // ===== Colors: morning (light) or evening (dark) =====
  bool get isMorning => widget.isMorning;
  Color get background => isMorning ? AppColors.cream : AppColors.nightGround;
  Color get card =>
      isMorning ? Colors.white : Colors.white.withValues(alpha: 0.07);
  Color get text => isMorning ? AppColors.ink : const Color(0xFFEEF1F6);
  Color get muted => isMorning ? AppColors.muted : const Color(0xFFAEB4CC);
  Color get divider => isMorning
      ? const Color(0xFFF1E6D8)
      : Colors.white.withValues(alpha: 0.08);
  Color get offTrack =>
      isMorning ? const Color(0xFFDCCFBF) : const Color(0xFF3A3556);

  // Shows "coming soon" for parts we build later
  void _soon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('قريباً بإذن الله')),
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
                _myAdhkarCard(),
                const SizedBox(height: 22),
                _sectionTitle('الإشعارات'),
                _notificationsCard(),
                const SizedBox(height: 22),
                _sectionTitle('حجم خط الأذكار'),
                _fontSizeCard(),
                const SizedBox(height: 22),
                _sectionTitle('اللغة'),
                _languageRow(),
                const SizedBox(height: 22),
                _sectionTitle('عن التطبيق'),
                _aboutCard(),
                const SizedBox(height: 28),
                _footer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ===== Header: small sky scene, back button and title =====
  Widget _header() {
    return Container(
      height: 190,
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
          Positioned.fill(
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
              child: Row(
                children: [
                  // Back button: glass, like the home buttons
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
                    'الإعدادات',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===== A rounded card. Glass with a thin border in the evening =====
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: card,
      borderRadius: BorderRadius.circular(20),
      border: isMorning
          ? null
          : Border.all(color: Colors.white.withValues(alpha: 0.10)),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: muted,
        ),
      ),
    );
  }

  // A colored square with an icon inside
  Widget _iconTile(IconData icon, Color color, {double size = 36}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isMorning ? 0.14 : 0.18),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }

  // ===== أذكاري =====
  Widget _myAdhkarCard() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => MyAdhkarScreen(isMorning: isMorning),
          ),
        ),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: _cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.peach, AppColors.coral],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.menu_book_rounded, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'أذكاري',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: text,
                      ),
                    ),
                    Text(
                      'اختر الأذكار من القائمة الموثوقة',
                      style: TextStyle(fontSize: 13, color: muted),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: muted),
            ],
          ),
        ),
      ),
    );
  }

  // ===== الإشعارات =====
  Widget _notificationsCard() {
    const titles = [
      'تنبيه أذكار الصباح',
      'تنبيه أذكار المساء',
    ];
    final subtitles = [
      'كل يوم ${NotificationService.label(times[0])}',
      'كل يوم ${NotificationService.label(times[1])}',
    ];
    const colors = [AppColors.peach, AppColors.moonGlow];
    const icons = [
      Icons.wb_sunny_rounded,
      Icons.nightlight_round,
    ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < 2; i++)
            InkWell(
              // Tap the row to change the time
              onTap: () => _pickTime(i),
              child: Container(
              constraints: const BoxConstraints(minHeight: 64),
              decoration: BoxDecoration(
                border: i < 1
                    ? Border(bottom: BorderSide(color: divider))
                    : null,
              ),
              child: Row(
                children: [
                  _iconTile(icons[i], colors[i]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titles[i],
                          style: TextStyle(fontSize: 15, color: text),
                        ),
                        Text(
                          subtitles[i],
                          style: TextStyle(fontSize: 12, color: muted),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: notifications[i],
                    onChanged: (on) => _setNotification(i, on),
                    thumbColor: const WidgetStatePropertyAll(Colors.white),
                    trackOutlineColor:
                        const WidgetStatePropertyAll(Colors.transparent),
                    trackColor: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? AppColors.coral
                          : offTrack,
                    ),
                  ),
                ],
              ),
            ),
            ),
        ],
      ),
    );
  }

  // ===== حجم الخط =====
  Widget _fontSizeCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Text(
            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Amiri',
              fontSize: fontSize,
              height: 1.8,
              color: text,
            ),
          ),
          Row(
            children: [
              Text(
                'أ',
                style: TextStyle(fontFamily: 'Amiri', fontSize: 14, color: muted),
              ),
              Expanded(
                child: Slider(
                  value: fontSize,
                  min: 18,
                  max: 36,
                  divisions: 9,
                  activeColor: AppColors.coral,
                  inactiveColor: offTrack,
                  semanticFormatterCallback: (v) => 'حجم الخط ${v.round()}',
                  onChanged: (v) {
                    setState(() => fontSize = v);
                    FontSizeService.preview(v);
                  },
                  // Saved once, when the finger leaves the slider
                  onChangeEnd: FontSizeService.save,
                ),
              ),
              Text(
                'أ',
                style: TextStyle(fontFamily: 'Amiri', fontSize: 24, color: muted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ===== اللغة =====
  Widget _languageRow() {
    return Row(
      children: [
        // Arabic: chosen
        Expanded(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.coral, width: 2),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'العربية',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: text,
                    ),
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.coral,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 14, color: Colors.white),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        // English: coming soon
        Expanded(
          child: Container(
            height: 56,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: isMorning
                  ? const Color(0xFFF4ECE1)
                  : Colors.white.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isMorning
                    ? Colors.transparent
                    : Colors.white.withValues(alpha: 0.08),
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'English',
                    style: TextStyle(fontSize: 15, color: muted),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: isMorning
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'قريباً',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isMorning ? AppColors.plum : AppColors.moonGlow,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===== عن التطبيق =====
  Widget _aboutCard() {
    const titles = [
      'المساعدة والأسئلة الشائعة',
      'تواصل معنا',
      'شارك التطبيق',
      'قيّم التطبيق',
      'المصادر',
      'سياسة الخصوصية',
    ];
    const subtitles = [
      'كيف يعمل التطبيق والتتبّع',
      'شكوى أو اقتراح أو أي ملاحظة',
      'الدال على الخير كفاعله',
      'تقييمك يساعد غيرك على الوصول إليه',
      'HadeethEnc.com وحصن المسلم',
      'لا نجمع أي بيانات',
    ];
    const icons = [
      Icons.help_outline_rounded,
      Icons.mail_outline_rounded,
      Icons.share_rounded,
      Icons.star_outline_rounded,
      Icons.auto_stories_outlined,
      Icons.shield_outlined,
    ];
    final colors = isMorning
        ? const [
            Color(0xFF4B3A7A),
            Color(0xFF3F7D5C),
            Color(0xFFB5652D),
            Color(0xFFC0583E),
            AppColors.plum,
            Color(0xFF3C5A80),
          ]
        : const [
            Color(0xFFC9D4F2),
            Color(0xFF8FD1AC),
            Color(0xFFF6B77C),
            Color(0xFFF09A82),
            Color(0xFFF3DCC2),
            Color(0xFFA9C3E6),
          ];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (var i = 0; i < titles.length; i++)
            InkWell(
              onTap: _soon, // each link is built later
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                decoration: BoxDecoration(
                  border: i < titles.length - 1
                      ? Border(bottom: BorderSide(color: divider))
                      : null,
                ),
                child: Row(
                  children: [
                    _iconTile(icons[i], colors[i]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            titles[i],
                            style: TextStyle(fontSize: 15, color: text),
                          ),
                          Text(
                            subtitles[i],
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: muted, size: 20),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===== التذييل =====
  Widget _footer() {
    return Column(
      children: [
        Text(
          'بك نحيا',
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: isMorning ? AppColors.plum : AppColors.moon,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'بدون إعلانات · بدون تتبّع · كل بياناتك على جهازك',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: muted),
        ),
        const SizedBox(height: 4),
        Text('الإصدار ١.٠', style: TextStyle(fontSize: 12, color: muted)),
      ],
    );
  }
}

/// The small scene at the bottom of the header: sun or moon, and two dunes.
class MiniScenePainter extends CustomPainter {
  final bool isMorning;
  final Color ground; // the last dune has the page color, so they join

  const MiniScenePainter({required this.isMorning, required this.ground});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 390, size.height / 190);

    if (isMorning) {
      canvas.drawCircle(
        const Offset(90, 150),
        26,
        Paint()..color = const Color(0xFFFFD9A0).withValues(alpha: 0.6),
      );
      canvas.drawCircle(
        const Offset(90, 150),
        16,
        Paint()..color = AppColors.sun,
      );
    } else {
      canvas.drawCircle(
        const Offset(90, 120),
        26,
        Paint()..color = AppColors.moonGlow.withValues(alpha: 0.18),
      );
      final full = Path()
        ..addOval(Rect.fromCircle(center: const Offset(90, 120), radius: 16));
      final bite = Path()
        ..addOval(Rect.fromCircle(center: const Offset(97, 114), radius: 14));
      canvas.drawPath(
        Path.combine(PathOperation.difference, full, bite),
        Paint()..color = AppColors.moon,
      );
    }

    final backDune = Path()
      ..moveTo(0, 150)
      ..cubicTo(90, 128, 180, 146, 260, 136)
      ..cubicTo(320, 128, 360, 140, 390, 138)
      ..lineTo(390, 190)
      ..lineTo(0, 190)
      ..close();
    canvas.drawPath(
      backDune,
      Paint()
        ..color = isMorning ? AppColors.duneRose : AppColors.nightDuneFar,
    );

    final frontDune = Path()
      ..moveTo(0, 170)
      ..cubicTo(110, 156, 210, 174, 300, 164)
      ..cubicTo(340, 160, 370, 166, 390, 165)
      ..lineTo(390, 192)
      ..lineTo(0, 192)
      ..close();
    canvas.drawPath(frontDune, Paint()..color = ground);
  }

  @override
  bool shouldRepaint(MiniScenePainter old) =>
      old.isMorning != isMorning || old.ground != ground;
}
