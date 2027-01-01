import 'package:flutter/material.dart';

// House with a door for the Home tab, no icon in our sets has this shape
class HomeIcon extends StatelessWidget {
  const HomeIcon({super.key, this.filled = false});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _HomePainter(theme.color ?? Colors.black, filled),
    );
  }
}

class _HomePainter extends CustomPainter {
  const _HomePainter(this.color, this.filled);

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24 x 24 grid
    canvas.scale(size.width / 24);
    final house = Path()
      ..moveTo(3.5, 10.6)
      ..quadraticBezierTo(3.5, 9.4, 4.4, 8.7)
      ..lineTo(10.6, 3.6)
      ..quadraticBezierTo(12, 2.5, 13.4, 3.6)
      ..lineTo(19.6, 8.7)
      ..quadraticBezierTo(20.5, 9.4, 20.5, 10.6)
      ..lineTo(20.5, 18.5)
      ..quadraticBezierTo(20.5, 20.5, 18.5, 20.5)
      ..lineTo(15.5, 20.5)
      // Door
      ..lineTo(15.5, 15.5)
      ..quadraticBezierTo(15.5, 14, 14, 14)
      ..lineTo(10, 14)
      ..quadraticBezierTo(8.5, 14, 8.5, 15.5)
      ..lineTo(8.5, 20.5)
      ..lineTo(5.5, 20.5)
      ..quadraticBezierTo(3.5, 20.5, 3.5, 18.5)
      ..close();

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.8
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(house, paint);
    if (filled) canvas.drawPath(house, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_HomePainter old) =>
      old.color != color || old.filled != filled;
}
