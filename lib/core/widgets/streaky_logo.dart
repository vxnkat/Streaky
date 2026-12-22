import 'package:flutter/material.dart';

/// The Streaky mark: a purple fire with a lick of flame on the left.
class StreakyLogo extends StatelessWidget {
  const StreakyLogo({super.key, this.size = 96, this.glow = true});

  final double size;
  final bool glow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: StreakyFlamePainter(glow: glow)),
      );
}

class StreakyFlamePainter extends CustomPainter {
  const StreakyFlamePainter({this.glow = true});

  final bool glow;

  // Cubic segments (c1x, c1y, c2x, c2y, x, y) in a unit square, starting at
  // the bottom centre and walking clockwise round the flame.
  static const _curves = <List<double>>[
    [0.20, 0.99, 0.09, 0.72, 0.24, 0.50],
    [0.29, 0.43, 0.36, 0.40, 0.38, 0.29],
    [0.39, 0.22, 0.37, 0.15, 0.33, 0.09],
    [0.46, 0.15, 0.51, 0.24, 0.51, 0.33],
    [0.53, 0.20, 0.59, 0.10, 0.66, 0.01],
    [0.65, 0.20, 0.75, 0.30, 0.81, 0.47],
    [0.91, 0.73, 0.80, 0.99, 0.50, 0.99],
  ];

  static Path _path(Size size, double k) {
    Offset at(double x, double y) => Offset(
          size.width * (0.5 + (x - 0.5) * k),
          size.height * (0.99 + (y - 0.99) * k),
        );
    final start = at(0.50, 0.99);
    final path = Path()..moveTo(start.dx, start.dy);
    for (final c in _curves) {
      final a = at(c[0], c[1]);
      final b = at(c[2], c[3]);
      final e = at(c[4], c[5]);
      path.cubicTo(a.dx, a.dy, b.dx, b.dy, e.dx, e.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final body = _path(size, 1);

    if (glow) {
      canvas.drawPath(
        body,
        Paint()
          ..color = const Color(0xFFB44CFF).withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.width * 0.06),
      );
    }

    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF0D6FF),
            Color(0xFFCE88FF),
            Color(0xFF9646F0),
            Color(0xFF541CAA),
          ],
          stops: [0, 0.28, 0.62, 1],
        ).createShader(rect),
    );

    canvas.drawPath(
      _path(size, 0.52),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF5FF), Color(0xFFF0C8FF), Color(0xFFBE78FF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(StreakyFlamePainter oldDelegate) =>
      oldDelegate.glow != glow;
}
