/// Color tokens for Sakeenah.
///
/// Layer: core/theme. Every color in the app comes from here — widgets never
/// hardcode hex values — so the whole app can be re-skinned by editing this
/// one file. Values come from the prompt's palette (§4) plus the few extra
/// shades the design mockup uses (hero panel, body text, muted icons).
library;

import 'package:flutter/widgets.dart';

/// The app's palette. Names describe the role, not the hue, so a re-skin
/// only changes values.
abstract final class AppColors {
  /// Warm cream page background.
  static const background = Color(0xFFFBF7EF);

  /// Cards, sidebar, bottom bar, sign-in sheet.
  static const surface = Color(0xFFFFFFFF);

  /// Brand accent (deep emerald): selected states, references, focused input.
  static const primary = Color(0xFF1E6F54);

  /// Darker accent for hover/pressed states on links and buttons.
  static const primaryPressed = Color(0xFF164F3C);

  /// Text/icons drawn on top of [primary].
  static const onPrimary = Color(0xFFFFFFFF);

  /// Soft accent fill: active nav item, avatar circle.
  static const softAccent = Color(0xFFE7F0EA);

  /// Sign-in branding panel (slightly cooler than [softAccent]).
  static const heroPanel = Color(0xFFEAF1EC);

  /// Decorative gold — use sparingly (the star in the logo mark).
  static const gold = Color(0xFFBE9B4E);

  /// Headings and primary UI text.
  static const textPrimary = Color(0xFF1F2420);

  /// Arabic verse text.
  static const arabicText = Color(0xFF23281F);

  /// Body copy and English translations.
  static const textBody = Color(0xFF4B4F46);

  /// Secondary labels ("Assalamu Alaikum", subtitles).
  static const textSecondary = Color(0xFF6B6F68);

  /// Slightly darker secondary used for taglines/descriptions.
  static const textSecondaryStrong = Color(0xFF5B6158);

  /// Unselected icons (outlined heart, inactive tab).
  static const iconMuted = Color(0xFF9A9C94);

  /// Input placeholder, search icon, footnotes.
  static const textPlaceholder = Color(0xFF8B8F86);

  /// Unselected feeling chip fill.
  static const chipBackground = Color(0xFFF1EDE2);

  /// Hairline borders on cards, sidebar, bottom bar.
  static const border = Color(0xFFECE7DA);

  /// Stronger border for outlined controls (Google button).
  static const borderStrong = Color(0xFFDEDAD0);

  /// Errors (not in the mockup; a muted red that sits well on cream).
  static const error = Color(0xFFB3261E);
}

/// Corner radii from the mockup.
abstract final class AppRadii {
  static const card = 18.0;
  static const input = 16.0;
  static const button = 14.0;
  static const navItem = 12.0;

  /// Fully rounded pills (feeling chips).
  static const pill = 999.0;
}
