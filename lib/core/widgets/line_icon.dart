import 'package:flutter/material.dart';

enum LineIconShape {
  bath,
  stairs,
  sofa,
  building,
  paw,
  car,
  moto,
  bike,
  bed,
  logout,
}

// Thin icons that fit CupertinoIcons. There they are solid or missing,
// and the Material ones have thicker lines.
class LineIcon extends StatelessWidget {
  const LineIcon(this.shape, {super.key});

  final LineIconShape shape;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 24),
      painter: _LinePainter(shape, theme.color ?? Colors.black),
    );
  }
}

class _LinePainter extends CustomPainter {
  const _LinePainter(this.shape, this.color);

  final LineIconShape shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 24 x 24 grid
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = switch (shape) {
      LineIconShape.bath => _bath(),
      LineIconShape.stairs => _stairs(),
      LineIconShape.sofa => _sofa(),
      LineIconShape.building => _building(),
      LineIconShape.paw => _paw(),
      LineIconShape.car => _car(),
      LineIconShape.moto => _moto(),
      LineIconShape.bike => _bike(),
      LineIconShape.bed => _bed(),
      LineIconShape.logout => _logout(),
    };
    canvas.drawPath(path, paint);
  }

  Path _bath() => Path()
    // Tub
    ..moveTo(2, 12.5)
    ..lineTo(22, 12.5)
    ..moveTo(3.5, 12.5)
    ..lineTo(3.5, 15)
    ..quadraticBezierTo(3.5, 19, 7.5, 19)
    ..lineTo(16.5, 19)
    ..quadraticBezierTo(20.5, 19, 20.5, 15)
    ..lineTo(20.5, 12.5)
    // Feet
    ..moveTo(7, 19)
    ..lineTo(6, 21.5)
    ..moveTo(17, 19)
    ..lineTo(18, 21.5)
    // Shower
    ..moveTo(5.5, 12.5)
    ..lineTo(5.5, 5.5)
    ..quadraticBezierTo(5.5, 3, 8, 3)
    ..quadraticBezierTo(10.5, 3, 10.5, 5.5)
    ..moveTo(8.5, 6.5)
    ..lineTo(12.5, 6.5);

  Path _stairs() => Path()
    ..moveTo(2.5, 20)
    ..lineTo(7, 20)
    ..lineTo(7, 15.5)
    ..lineTo(11.5, 15.5)
    ..lineTo(11.5, 11)
    ..lineTo(16, 11)
    ..lineTo(16, 6.5)
    ..lineTo(21.5, 6.5);

  Path _sofa() => Path()
    // Back
    ..moveTo(5, 10)
    ..lineTo(5, 7.5)
    ..quadraticBezierTo(5, 5, 7.5, 5)
    ..lineTo(16.5, 5)
    ..quadraticBezierTo(19, 5, 19, 7.5)
    ..lineTo(19, 10)
    // Arms and seat
    ..moveTo(6.5, 14)
    ..lineTo(6.5, 12)
    ..arcToPoint(
      const Offset(2.5, 12),
      radius: const Radius.circular(2),
      clockwise: false,
    )
    ..lineTo(2.5, 16)
    ..quadraticBezierTo(2.5, 18, 4.5, 18)
    ..lineTo(19.5, 18)
    ..quadraticBezierTo(21.5, 18, 21.5, 16)
    ..lineTo(21.5, 12)
    ..arcToPoint(
      const Offset(17.5, 12),
      radius: const Radius.circular(2),
      clockwise: false,
    )
    ..lineTo(17.5, 14)
    ..close()
    // Feet
    ..moveTo(5.5, 18)
    ..lineTo(5.5, 20)
    ..moveTo(18.5, 18)
    ..lineTo(18.5, 20);

  Path _building() {
    final path = Path()
      ..moveTo(2.5, 21)
      ..lineTo(21.5, 21)
      ..moveTo(4.5, 21)
      ..lineTo(4.5, 4.5)
      ..quadraticBezierTo(4.5, 3, 6, 3)
      ..lineTo(12, 3)
      ..quadraticBezierTo(13.5, 3, 13.5, 4.5)
      ..lineTo(13.5, 21)
      ..moveTo(13.5, 9.5)
      ..lineTo(18, 9.5)
      ..quadraticBezierTo(19.5, 9.5, 19.5, 11)
      ..lineTo(19.5, 21);
    // Windows
    for (final y in [7.0, 11.0, 15.0]) {
      path
        ..moveTo(7.5, y)
        ..lineTo(10.5, y);
    }
    return path
      ..moveTo(16.5, 13.5)
      ..lineTo(16.5, 13.6)
      ..moveTo(16.5, 17)
      ..lineTo(16.5, 17.1);
  }

  Path _paw() => Path()
    ..addOval(const Rect.fromLTWH(2.5, 8.5, 3.6, 4.8))
    ..addOval(const Rect.fromLTWH(7.1, 3.5, 3.8, 5.2))
    ..addOval(const Rect.fromLTWH(13.1, 3.5, 3.8, 5.2))
    ..addOval(const Rect.fromLTWH(17.9, 8.5, 3.6, 4.8))
    ..moveTo(12, 11.5)
    ..cubicTo(9, 11.5, 6, 15.5, 6, 18)
    ..cubicTo(6, 21.5, 9.5, 20, 12, 20)
    ..cubicTo(14.5, 20, 18, 21.5, 18, 18)
    ..cubicTo(18, 15.5, 15, 11.5, 12, 11.5)
    ..close();

  Path _car() => Path()
    // From the side
    ..moveTo(4.5, 17)
    ..lineTo(3.5, 17)
    ..quadraticBezierTo(2, 17, 2, 15.5)
    ..lineTo(2, 13)
    ..quadraticBezierTo(2, 11.3, 3.7, 11)
    ..lineTo(5.5, 10.7)
    ..lineTo(8, 7.2)
    ..quadraticBezierTo(8.6, 6.5, 9.5, 6.5)
    ..lineTo(14, 6.5)
    ..quadraticBezierTo(14.9, 6.5, 15.5, 7.1)
    ..lineTo(19, 10.7)
    ..quadraticBezierTo(22, 11.2, 22, 13.5)
    ..lineTo(22, 15.5)
    ..quadraticBezierTo(22, 17, 20.5, 17)
    ..lineTo(19.5, 17)
    ..moveTo(9.5, 17)
    ..lineTo(14.5, 17)
    ..moveTo(5.5, 10.7)
    ..lineTo(19, 10.7)
    ..moveTo(11.7, 6.5)
    ..lineTo(11.7, 10.7)
    ..addOval(Rect.fromCircle(center: const Offset(7, 17), radius: 2.5))
    ..addOval(Rect.fromCircle(center: const Offset(17, 17), radius: 2.5));

  Path _moto() => Path()
    // A scooter, the usual one here
    ..addOval(Rect.fromCircle(center: const Offset(5.5, 17.5), radius: 2.8))
    ..addOval(Rect.fromCircle(center: const Offset(18.5, 17.5), radius: 2.8))
    ..moveTo(8.3, 17.5)
    ..lineTo(13, 17.5)
    ..quadraticBezierTo(14.5, 12.5, 17.3, 11.5)
    ..lineTo(15.3, 5)
    ..lineTo(12.8, 5)
    ..moveTo(17.3, 11.5)
    ..lineTo(18.5, 14.7)
    // Seat and back
    ..moveTo(3.5, 10.5)
    ..lineTo(10.5, 10.5)
    ..quadraticBezierTo(10.5, 14, 12.3, 17.5)
    ..moveTo(4, 10.5)
    ..quadraticBezierTo(2.3, 12, 2.5, 14.8);

  Path _bike() => Path()
    ..addOval(Rect.fromCircle(center: const Offset(5.5, 16), radius: 3.8))
    ..addOval(Rect.fromCircle(center: const Offset(18.5, 16), radius: 3.8))
    // Frame
    ..moveTo(5.5, 16)
    ..lineTo(8.7, 9.5)
    ..lineTo(15.8, 9.5)
    ..lineTo(11.5, 16)
    ..close()
    ..moveTo(11.5, 16)
    ..lineTo(8, 7)
    // Saddle, fork and handlebar
    ..moveTo(6.3, 7)
    ..lineTo(9.7, 7)
    ..moveTo(18.5, 16)
    ..lineTo(15, 5.5)
    ..lineTo(17.5, 5.5);

  Path _bed() => Path()
    // Headboard and pillows
    ..moveTo(4.5, 11.5)
    ..lineTo(4.5, 7)
    ..quadraticBezierTo(4.5, 5, 6.5, 5)
    ..lineTo(17.5, 5)
    ..quadraticBezierTo(19.5, 5, 19.5, 7)
    ..lineTo(19.5, 11.5)
    ..moveTo(7.5, 11.5)
    ..lineTo(7.5, 9)
    ..lineTo(16.5, 9)
    ..lineTo(16.5, 11.5)
    ..moveTo(12, 9)
    ..lineTo(12, 11.5)
    // Mattress and legs
    ..moveTo(2.5, 19.5)
    ..lineTo(2.5, 13.5)
    ..quadraticBezierTo(2.5, 11.5, 4.5, 11.5)
    ..lineTo(19.5, 11.5)
    ..quadraticBezierTo(21.5, 11.5, 21.5, 13.5)
    ..lineTo(21.5, 19.5)
    ..moveTo(2.5, 17)
    ..lineTo(21.5, 17);

  // The arrow goes out, CupertinoIcons has only one that goes in
  Path _logout() => Path()
    ..moveTo(13.5, 7.5)
    ..lineTo(13.5, 6)
    ..quadraticBezierTo(13.5, 4, 11.5, 4)
    ..lineTo(5.5, 4)
    ..quadraticBezierTo(3.5, 4, 3.5, 6)
    ..lineTo(3.5, 18)
    ..quadraticBezierTo(3.5, 20, 5.5, 20)
    ..lineTo(11.5, 20)
    ..quadraticBezierTo(13.5, 20, 13.5, 18)
    ..lineTo(13.5, 16.5)
    ..moveTo(8.5, 12)
    ..lineTo(21, 12)
    ..moveTo(17.5, 8.5)
    ..lineTo(21, 12)
    ..lineTo(17.5, 15.5);

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.shape != shape || old.color != color;
}
