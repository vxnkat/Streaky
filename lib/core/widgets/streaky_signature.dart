import 'dart:ui';

/// Hand-drawn cursive "Streaky" signature, stored as pen points and smoothed
/// into curves (Catmull-Rom). Used by the opening animation.
class StreakySignature {
  const StreakySignature._();

  static const double boxWidth = 1000;
  static const double boxHeight = 430;

  // Each stroke is a flat list: x0, y0, x1, y1, ...
  static const List<List<double>> _strokes = <List<double>>[
    [205, 95, 160, 60, 105, 62, 72, 100, 90, 150, 150, 195, 205, 245, 200, 300, 150, 335, 95, 325, 62, 290],
    [292, 88, 288, 150, 290, 215, 305, 258, 335, 268, 365, 250, 385, 215, 392, 182, 415, 172, 440, 188, 452, 214, 470, 225, 505, 215, 535, 205, 540, 180, 515, 168, 485, 180, 470, 215, 480, 248, 515, 262, 550, 252, 572, 232, 590, 205, 612, 190, 610, 185, 580, 195, 570, 225, 590, 255, 625, 255, 645, 225, 648, 190, 650, 235, 655, 258, 680, 262, 705, 240, 722, 150, 738, 70, 750, 50, 748, 85, 738, 160, 735, 262, 760, 225, 790, 200, 770, 225, 775, 245, 800, 262, 830, 255, 850, 235, 860, 185, 870, 235, 900, 255, 925, 235, 935, 180, 930, 260, 915, 330, 880, 375, 840, 372, 835, 345, 870, 335, 800, 372, 650, 392, 450, 396, 300, 388, 140, 374],
    [255, 172, 300, 165, 350, 168],
  ];

  /// All strokes as one [Path] scaled to fit [size] (keeps proportions,
  /// centred). Every stroke becomes its own contour, in writing order.
  static Path build(Size size) {
    final scale = size.width / boxWidth < size.height / boxHeight
        ? size.width / boxWidth
        : size.height / boxHeight;
    final dx = (size.width - boxWidth * scale) / 2;
    final dy = (size.height - boxHeight * scale) / 2;
    Offset at(List<double> s, int i) {
      final last = s.length ~/ 2 - 1;
      final k = i < 0 ? 0 : (i > last ? last : i);
      return Offset(dx + s[k * 2] * scale, dy + s[k * 2 + 1] * scale);
    }

    final path = Path();
    for (final s in _strokes) {
      final n = s.length ~/ 2;
      path.moveTo(at(s, 0).dx, at(s, 0).dy);
      for (var i = 0; i < n - 1; i++) {
        final p0 = at(s, i - 1);
        final p1 = at(s, i);
        final p2 = at(s, i + 1);
        final p3 = at(s, i + 2);
        final c1 = p1 + (p2 - p0) / 6;
        final c2 = p2 - (p3 - p1) / 6;
        path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
      }
    }
    return path;
  }
}
