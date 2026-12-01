/// The Sakeenah logo mark: an emerald crescent with a small gold star.
///
/// Layer: shared/widgets. Used in the sidebar header (crescent only, small)
/// and on the sign-in screen (inside a white circle, with the star). Drawn
/// with a `CustomPainter` so it needs no SVG dependency and stays crisp at
/// any size.
library;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';

class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 28, this.showStar = false});

  /// Width and height of the crescent.
  final double size;

  /// Whether to draw the gold star at the top-right (sign-in hero only).
  final bool showStar;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _LogoPainter(showStar: showStar),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.showStar});

  final bool showStar;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    // Crescent = full disc minus a disc shifted up and to the right.
    final outer = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(s * 0.48, s * 0.52), radius: s * 0.42),
      );
    final cut = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(s * 0.66, s * 0.36), radius: s * 0.34),
      );
    canvas.drawPath(
      Path.combine(PathOperation.difference, outer, cut),
      Paint()..color = AppColors.primary,
    );

    if (showStar) {
      // Four-point sparkle sitting inside the crescent's opening.
      final c = Offset(s * 0.80, s * 0.20);
      final r = s * 0.13;
      final star = Path()
        ..moveTo(c.dx, c.dy - r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
        ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
        ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
        ..close();
      canvas.drawPath(star, Paint()..color = AppColors.gold);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.showStar != showStar;
}
