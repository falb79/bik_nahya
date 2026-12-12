import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// The sunrise scene: sun, dunes, mosque and palm.
class SunriseScene extends StatelessWidget {
  const SunriseScene({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: CustomPaint(painter: _SunrisePainter()),
    );
  }
}

class _SunrisePainter extends CustomPainter {
  const _SunrisePainter();

  @override
  void paint(Canvas canvas, Size size) {
    // We draw on a 390 x 220 grid, then stretch it to the real size.
    canvas.scale(size.width / 390, size.height / 220);

    // Sun glow, then the sun
    canvas.drawCircle(
      const Offset(150, 112),
      62,
      Paint()..color = AppColors.sun.withValues(alpha: 0.5),
    );
    canvas.drawCircle(const Offset(150, 112), 34, Paint()..color = AppColors.sun);

    // Back dune
    final backDune = Path()
      ..moveTo(0, 130)
      ..cubicTo(80, 96, 160, 118, 230, 104)
      ..cubicTo(300, 92, 350, 112, 390, 106)
      ..lineTo(390, 220)
      ..lineTo(0, 220)
      ..close();
    canvas.drawPath(backDune, Paint()..color = AppColors.duneRose);

    // Mosque: body, dome, minaret, minaret cap
    final mosquePaint = Paint()..color = AppColors.plum;
    canvas.drawRect(const Rect.fromLTWH(262, 112, 52, 34), mosquePaint);
    final dome = Path()
      ..moveTo(266, 112)
      ..quadraticBezierTo(288, 78, 310, 112)
      ..close();
    canvas.drawPath(dome, mosquePaint);
    canvas.drawRect(const Rect.fromLTWH(320, 84, 7, 62), mosquePaint);
    final cap = Path()
      ..moveTo(318, 84)
      ..lineTo(323.5, 72)
      ..lineTo(329, 84)
      ..close();
    canvas.drawPath(cap, mosquePaint);

    // Middle dune
    final midDune = Path()
      ..moveTo(0, 160)
      ..cubicTo(90, 130, 170, 152, 250, 138)
      ..cubicTo(320, 126, 360, 144, 390, 142)
      ..lineTo(390, 220)
      ..lineTo(0, 220)
      ..close();
    canvas.drawPath(midDune, Paint()..color = AppColors.duneClay);

    // Palm: trunk and four leaves (lines only, not filled)
    final palmPaint = Paint()
      ..color = AppColors.plum
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final palm = Path()
      ..moveTo(64, 176)
      ..quadraticBezierTo(60, 150, 68, 126)
      ..moveTo(68, 126)
      ..relativeQuadraticBezierTo(-18, -2, -26, 10)
      ..moveTo(68, 126)
      ..relativeQuadraticBezierTo(16, -6, 26, 4)
      ..moveTo(68, 126)
      ..relativeQuadraticBezierTo(-8, -14, -22, -14)
      ..moveTo(68, 126)
      ..relativeQuadraticBezierTo(6, -14, 20, -16);
    canvas.drawPath(palm, palmPaint);

    // Front dune (sunlit sand)
    final frontDune = Path()
      ..moveTo(0, 188)
      ..cubicTo(100, 170, 200, 192, 280, 178)
      ..cubicTo(330, 170, 370, 180, 390, 178)
      ..lineTo(390, 220)
      ..lineTo(0, 220)
      ..close();
    canvas.drawPath(frontDune, Paint()..color = AppColors.sand);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}