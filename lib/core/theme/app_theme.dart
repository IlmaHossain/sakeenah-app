/// Builds the forui theme (and its approximate Material theme) from the
/// tokens in [AppColors] and [AppFonts].
///
/// Layer: core/theme. `app.dart` is the only consumer: it passes
/// [AppTheme.forui] to `FTheme` and [AppTheme.material] to `MaterialApp`, so
/// forui widgets and the occasional Material widget share one palette.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  /// Touch sizing on phones, denser desktop sizing elsewhere (web/desktop).
  static bool get _touch =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;

  /// Maps our semantic tokens onto forui's color slots.
  ///
  /// forui's `secondary` drives selected sidebar items, so it gets the soft
  /// emerald fill; `muted` drives quiet fills, so it gets the chip beige.
  static final colors = FColors(
    brightness: Brightness.light,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
    barrier: const Color(0x33000000),
    background: AppColors.background,
    foreground: AppColors.textPrimary,
    primary: AppColors.primary,
    primaryForeground: AppColors.onPrimary,
    secondary: AppColors.softAccent,
    secondaryForeground: AppColors.primary,
    muted: AppColors.chipBackground,
    mutedForeground: AppColors.textSecondary,
    destructive: AppColors.error,
    destructiveForeground: AppColors.onPrimary,
    error: AppColors.error,
    errorForeground: AppColors.onPrimary,
    card: AppColors.surface,
    border: AppColors.border,
  );

  /// The complete forui theme. Built once; the theme never changes at runtime.
  static final FThemeData forui = _build();

  /// Material fallback so any stray Material widget matches the palette.
  static final material = forui.toApproximateMaterialTheme();

  static FThemeData _build() {
    final touch = _touch;
    final typeface = FTypeface.inherit(
      colors: colors,
      touch: touch,
      fontFamily: AppFonts.ui,
    );
    final typography = FTypography(display: typeface, body: typeface);
    // forui's buttons, text fields and sidebar items read `borderRadius.md`;
    // the mockup's controls are rounder than forui's default 10px.
    const radius = FBorderRadius(
      sm: BorderRadius.all(Radius.circular(AppRadii.navItem)),
      md: BorderRadius.all(Radius.circular(AppRadii.button)),
      xl: BorderRadius.all(Radius.circular(AppRadii.card)),
    );
    final base = FStyle.inherit(
      colors: colors,
      typography: typography,
      touch: touch,
    );
    final style = FStyle(
      formFieldStyle: base.formFieldStyle,
      focusedOutlineStyle: FFocusedOutlineStyle(
        color: colors.primary,
        borderRadius: radius.md,
      ),
      iconStyle: base.iconStyle,
      sizes: base.sizes,
      tappableStyle: base.tappableStyle,
      borderRadius: radius,
    );
    const icons = FIcons.lucide();

    // The mockup puts the sidebar and bottom bar on white (surface) against
    // the cream page, with a hairline border. forui defaults both to the
    // page background, so override just the decoration.
    final sidebarStyle =
        FSidebarStyle.inherit(
          colors: colors,
          typography: typography,
          icons: icons,
          style: style,
          touch: touch,
        ).copyWith(
          constraints: const BoxConstraints.tightFor(width: 240),
          decoration: const DecorationDelta.value(
            BoxDecoration(
              color: AppColors.surface,
              border: Border(right: BorderSide(color: AppColors.border)),
            ),
          ),
        );
    final bottomBarStyle =
        FBottomNavigationBarStyle.inherit(
          colors: colors,
          typography: typography,
          style: style,
        ).copyWith(
          decoration: const DecorationDelta.value(
            BoxDecoration(color: AppColors.surface),
          ),
        );

    return FThemeData(
      colors: colors,
      touch: touch,
      debugLabel: 'Sakeenah Light',
      typography: typography,
      icons: icons,
      style: style,
      sidebarStyle: sidebarStyle,
      bottomNavigationBarStyle: bottomBarStyle,
    );
  }
}
