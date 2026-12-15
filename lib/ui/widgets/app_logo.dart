import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';

/// App mark: an emerald tile with a dirham-inspired "D" crossed by two bars.
/// Drawn in code so it is crisp at any size and needs no image asset.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 48, this.rounded = true});
  final double size;
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.emeraldDeep,
        borderRadius: BorderRadius.circular(rounded ? size * 0.28 : 0),
      ),
      child: CustomPaint(painter: DirhamMarkPainter()),
    );
  }
}

class DirhamMarkPainter extends CustomPainter {
  DirhamMarkPainter({this.color = AppColors.gold, this.barColor = AppColors.goldSoft});
  final Color color;
  final Color barColor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.085;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final left = s * 0.36;
    final top = s * 0.26;
    final bottom = s * 0.74;
    final h = bottom - top;
    final path = Path()
      ..moveTo(left, top)
      ..lineTo(left, bottom)
      ..moveTo(left, top)
      ..cubicTo(left + h * 0.95, top, left + h * 0.95, bottom, left, bottom);
    canvas.drawPath(path, p);

    final bar = Paint()
      ..color = barColor
      ..strokeWidth = stroke * 0.8
      ..strokeCap = StrokeCap.round;
    final barStart = s * 0.24;
    final barEnd = s * 0.73;
    canvas.drawLine(Offset(barStart, s * 0.44), Offset(barEnd, s * 0.44), bar);
    canvas.drawLine(Offset(barStart, s * 0.56), Offset(barEnd, s * 0.56), bar);
  }

  @override
  bool shouldRepaint(covariant DirhamMarkPainter old) =>
      old.color != color || old.barColor != barColor;
}
