/// Text styles for Sakeenah.
///
/// Layer: core/theme. Three typefaces, each with one job:
/// * **Inter** — all UI text (also the base family handed to forui).
/// * **Lora italic** — English verse translations.
/// * **Amiri** — Arabic verse text (RTL, generous line height) and the
///   "Sakeenah" wordmark.
///
/// Fonts are bundled under `assets/fonts/` and registered in `pubspec.yaml`.
library;

import 'package:flutter/widgets.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  static const ui = 'Inter';
  static const translation = 'Lora';
  static const arabic = 'Amiri';
}

/// Named styles used across screens. Sizes follow the mobile mockup; wide
/// layouts scale the few that differ at the call site.
abstract final class AppText {
  /// The "Sakeenah" wordmark (Amiri bold). Size varies by placement.
  static TextStyle wordmark(double size) => TextStyle(
    fontFamily: AppFonts.arabic,
    fontWeight: FontWeight.w700,
    fontSize: size,
    color: AppColors.textPrimary,
  );

  /// Screen titles ("Welcome", "Favorites").
  static const title = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  /// Section headings ("Today's Verses").
  static const sectionTitle = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const body = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 14,
    height: 1.6,
    color: AppColors.textSecondaryStrong,
  );

  /// Small secondary captions under headings.
  static const caption = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 13,
    color: AppColors.textSecondary,
  );

  /// "SURAH AL-INSHIRAH · 94:6" and group headers like "RESTLESS".
  static const overline = TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
    color: AppColors.primary,
  );

  /// Arabic verse text. Pair with `TextDirection.rtl`.
  static const arabic = TextStyle(
    fontFamily: AppFonts.arabic,
    fontSize: 22,
    height: 1.9,
    color: AppColors.arabicText,
  );

  /// English translation (Lora italic).
  static const translation = TextStyle(
    fontFamily: AppFonts.translation,
    fontStyle: FontStyle.italic,
    fontSize: 15,
    height: 1.5,
    color: AppColors.textBody,
  );
}
