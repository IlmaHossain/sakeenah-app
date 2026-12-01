/// The verse card used on Home, Search and Favorites.
///
/// Layer: shared/widgets. Purely presentational: it shows a [Verse] and
/// reports heart taps through [onToggleSaved]. Whoever builds it decides
/// what "saved" means, which keeps it reusable on every screen.
///
/// Layout (mockup): white card, 18px radius, hairline border. The top row
/// has the reference ("SURAH AL-INSHIRAH · 94:6") and a heart button. Then
/// the Arabic text, **right-to-left** in Amiri with 1.9 line height, then
/// the English translation in Lora italic.
library;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../data/models/verse.dart';

class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.verse,
    required this.saved,
    required this.onToggleSaved,
    this.arabicSize = 22,
    this.padding = const EdgeInsets.all(18),
  });

  final Verse verse;
  final bool saved;
  final VoidCallback onToggleSaved;

  /// 22 on phones, 24 in the wide layout.
  final double arabicSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x081F2420),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(verse.reference, style: AppText.overline),
              ),
            ),
            _HeartButton(saved: saved, onPress: onToggleSaved),
          ],
        ),
        Text(
          verse.arabicText,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.start,
          locale: const Locale('ar'),
          style: AppText.arabic.copyWith(fontSize: arabicSize),
        ),
        Text('"${verse.translation}"', style: AppText.translation),
      ],
    ),
  );
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({required this.saved, required this.onPress});

  final bool saved;
  final VoidCallback onPress;

  // forui sizes the icon button itself (a comfortable touch target).
  @override
  Widget build(BuildContext context) => FButton.icon(
    variant: FButtonVariant.ghost,
    semanticsLabel: saved ? 'Remove from saved' : 'Save verse',
    onPress: onPress,
    // Lucide only ships an outline heart, so the saved state paints a
    // solid heart of the same shape instead.
    child: saved
        ? const _SolidHeart()
        : const Icon(FLucideIcons.heart, color: AppColors.iconMuted, size: 20),
  );
}

/// A solid heart (CustomPaint), because the icon font only has outlines.
class _SolidHeart extends StatelessWidget {
  const _SolidHeart();

  @override
  // A tight box, because forui's icon slot gives loose constraints that
  // would shrink a bare CustomPaint.
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 20,
    child: CustomPaint(painter: _HeartPainter()),
  );
}

class _HeartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Same shape as the mockup's heart path (24×24 viewBox), scaled.
    final k = size.width / 24;
    final p = Path()
      ..moveTo(12 * k, 20.5 * k)
      ..cubicTo(12 * k, 20.5 * k, 4.9 * k, 16 * k, 2.4 * k, 11.9 * k)
      ..cubicTo(0.7 * k, 9 * k, 1.5 * k, 5.6 * k, 4.4 * k, 4.2 * k)
      ..cubicTo(6.6 * k, 3.1 * k, 9.1 * k, 4 * k, 12 * k, 7.2 * k)
      ..cubicTo(14.9 * k, 4 * k, 17.4 * k, 3.1 * k, 19.6 * k, 4.2 * k)
      ..cubicTo(22.5 * k, 5.6 * k, 23.3 * k, 9 * k, 21.5 * k, 11.9 * k)
      ..cubicTo(19 * k, 16 * k, 12 * k, 20.5 * k, 12 * k, 20.5 * k)
      ..close();
    canvas.drawPath(p, Paint()..color = AppColors.primary);
  }

  @override
  bool shouldRepaint(_HeartPainter oldDelegate) => false;
}
