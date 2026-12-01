/// The multicolor Google "G" for the "Continue with Google" button.
///
/// Layer: shared/widgets. Drawn with arcs in a `CustomPainter` so it needs
/// no SVG or image asset. It follows the standard four-color G with the
/// opening at the upper right and the blue crossbar.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _GooglePainter()),
  );
}

class _GooglePainter extends CustomPainter {
  // Google brand colors. Deliberately not theme tokens: the logo must not
  // change when the app is re-skinned.
  static const _blue = Color(0xFF4285F4);
  static const _green = Color(0xFF34A853);
  static const _yellow = Color(0xFFFBBC05);
  static const _red = Color(0xFFEA4335);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final stroke = s * 0.2;
    final rect = Rect.fromCircle(
      center: Offset(s / 2, s / 2),
      radius: (s - stroke) / 2,
    );
    double rad(double deg) => deg * math.pi / 180;
    Paint arcPaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    // Angles: degrees clockwise from 3 o'clock.
    canvas
      ..drawArc(rect, rad(200), rad(122), false, arcPaint(_red))
      ..drawArc(rect, rad(145), rad(56), false, arcPaint(_yellow))
      ..drawArc(rect, rad(40), rad(106), false, arcPaint(_green))
      ..drawArc(rect, rad(0), rad(41), false, arcPaint(_blue))
      // Crossbar from the center to the right edge.
      ..drawRect(
        Rect.fromLTWH(s / 2, (s - stroke) / 2, s / 2, stroke),
        Paint()..color = _blue,
      );
  }

  @override
  bool shouldRepaint(_GooglePainter oldDelegate) => false;
}
