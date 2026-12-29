import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// The night scene: stars, crescent moon, dark dunes and a lit mosque.
/// It fills the whole header (390 x 620 grid).
class NightScene extends StatelessWidget {
  const NightScene({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: CustomPaint(painter: _NightPainter()),
    );
  }
}

class _NightPainter extends CustomPainter {
  const _NightPainter();

  // x, y, radius of each star
  static const _stars = [
    [30.0, 40.0, 1.5], [90.0, 110.0, 1.2], [150.0, 30.0, 1.8],
    [200.0, 140.0, 1.1], [250.0, 60.0, 1.4], [330.0, 170.0, 1.2],
    [370.0, 30.0, 1.6], [60.0, 250.0, 1.1], [300.0, 290.0, 1.3],
    [120.0, 330.0, 1.0], [210.0, 380.0, 1.2], [350.0, 360.0, 1.0],
    [20.0, 180.0, 1.3], [170.0, 230.0, 1.0], [270.0, 210.0, 1.5],
  ];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 390, size.height / 620);

    // Stars
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.8);
    for (final s in _stars) {
      canvas.drawCircle(Offset(s[0], s[1]), s[2], starPaint);
    }

    // Crescent moon with a soft glow
    const center = Offset(305, 430);
    canvas.drawCircle(
      center,
      44,
      Paint()..color = AppColors.moonGlow.withValues(alpha: 0.18),
    );
    final full = Path()..addOval(Rect.fromCircle(center: center, radius: 24));
    final bite = Path()
      ..addOval(
        Rect.fromCircle(center: center.translate(10, -8), radius: 21),
      );
    final crescent = Path.combine(PathOperation.difference, full, bite);
    canvas.drawPath(crescent, Paint()..color = AppColors.moon);

    // Far dune
    final farDune = Path()
      ..moveTo(0, 510)
      ..cubicTo(80, 480, 160, 500, 230, 488)
      ..cubicTo(300, 478, 350, 496, 390, 492)
      ..lineTo(390, 620)
      ..lineTo(0, 620)
      ..close();
    canvas.drawPath(farDune, Paint()..color = AppColors.nightDuneFar);

    // Mosque with a lit window
    final mosquePaint = Paint()..color = AppColors.nightDuneMid;
    canvas.drawRect(const Rect.fromLTWH(70, 500, 52, 34), mosquePaint);
    final dome = Path()
      ..moveTo(74, 500)
      ..quadraticBezierTo(96, 466, 118, 500)
      ..close();
    canvas.drawPath(dome, mosquePaint);
    canvas.drawRect(const Rect.fromLTWH(56, 472, 7, 62), mosquePaint);
    final cap = Path()
      ..moveTo(54, 472)
      ..lineTo(59.5, 460)
      ..lineTo(65, 472)
      ..close();
    canvas.drawPath(cap, mosquePaint);
    canvas.drawRect(
      const Rect.fromLTWH(92, 514, 8, 12),
      Paint()..color = AppColors.windowGlow,
    );

    // Middle dune
    final midDune = Path()
      ..moveTo(0, 540)
      ..cubicTo(90, 512, 170, 534, 250, 520)
      ..cubicTo(320, 508, 360, 526, 390, 524)
      ..lineTo(390, 620)
      ..lineTo(0, 620)
      ..close();
    canvas.drawPath(midDune, Paint()..color = AppColors.nightDuneMid);

    // Palm on the right
    final palmPaint = Paint()
      ..color = AppColors.nightGround
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final palm = Path()
      ..moveTo(330, 572)
      ..quadraticBezierTo(334, 546, 326, 522)
      ..moveTo(326, 522)
      ..relativeQuadraticBezierTo(18, -2, 26, 10)
      ..moveTo(326, 522)
      ..relativeQuadraticBezierTo(-16, -6, -26, 4)
      ..moveTo(326, 522)
      ..relativeQuadraticBezierTo(8, -14, 22, -14)
      ..moveTo(326, 522)
      ..relativeQuadraticBezierTo(-6, -14, -20, -16);
    canvas.drawPath(palm, palmPaint);

    // Front dune, same color as the ground below the header
    final frontDune = Path()
      ..moveTo(0, 572)
      ..cubicTo(100, 554, 200, 574, 280, 562)
      ..cubicTo(330, 554, 370, 562, 390, 560)
      ..lineTo(390, 620)
      ..lineTo(0, 620)
      ..close();
    canvas.drawPath(frontDune, Paint()..color = AppColors.nightGround);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
