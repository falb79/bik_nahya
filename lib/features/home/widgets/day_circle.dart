import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

class DayCirclePainter extends CustomPainter {
  final bool morningDone;
  final bool eveningDone;

  DayCirclePainter({required this.morningDone, required this.eveningDone});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size; // مربع بحجم الويدجت كامل

    final empty = Paint()..color = Colors.white.withValues(alpha: 0.2);
    final sun = Paint()..color = AppColors.peach;
    final moon = Paint()..color = const Color(0xFFC9D4F2);

    // النص اليمين: الشمس
    canvas.drawArc(rect, -pi / 2, pi, true, morningDone ? sun : empty);

    // النص اليسار: القمر
    canvas.drawArc(rect, pi / 2, pi, true, eveningDone ? moon : empty);
  }

  @override
  bool shouldRepaint(DayCirclePainter old) =>
      old.morningDone != morningDone || old.eveningDone != eveningDone;
}
