/// Responsive breakpoint helper.
///
/// Layer: core/layout. The app has exactly two layouts:
/// * **narrow** (< 900px): phone-style, bottom tab bar.
/// * **wide** (≥ 900px): persistent left sidebar, content area beside it.
///
/// Screens and the app shell call [Breakpoints.isWide] (or use
/// [ResponsiveBuilder]) instead of comparing widths themselves, so the
/// threshold lives in one place.
///
/// Readable widths (Step 7): content never stretches across a huge window.
/// [ReadableWidth] pads a scroll view so its content stays at most
/// [Breakpoints.maxContentWide] beside the sidebar, or
/// [Breakpoints.maxContentNarrow] for the phone layout on a tablet. The
/// scroll view itself stays full width, so the scrollbar sits at the window
/// edge and the mouse wheel works anywhere.
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  /// Width at which the sidebar layout replaces the bottom tab bar.
  static const double wide = 900;

  /// Pure check, handy in tests and `LayoutBuilder` callbacks.
  static bool isWideWidth(double width) => width >= wide;

  /// Whether the current window is wide. Rebuilds the caller when the
  /// window is resized (uses `MediaQuery.sizeOf`).
  static bool isWide(BuildContext context) =>
      isWideWidth(MediaQuery.sizeOf(context).width);

  /// Widest the content column gets in the sidebar layout (2 card columns
  /// of about 510px).
  static const double maxContentWide = 1040;

  /// Widest the phone layout's column gets (tablets in portrait).
  static const double maxContentNarrow = 640;

  /// From here up, the narrow sign-in sheet groups its content in the
  /// middle instead of pinning the button to the bottom.
  static const double tablet = 600;
}

/// Gives [builder] a padding that keeps content at most [maxWidth] wide,
/// centered in the space available, and never less than [base].
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({
    super.key,
    required this.base,
    required this.maxWidth,
    required this.builder,
  });

  /// The screen's own padding (used as-is on smaller windows).
  final EdgeInsets base;

  /// Max width of the content inside [base]'s horizontal padding.
  final double maxWidth;
  final Widget Function(BuildContext context, EdgeInsets padding) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final extra = math.max(
        0.0,
        (constraints.maxWidth - base.horizontal - maxWidth) / 2,
      );
      return builder(context, base + EdgeInsets.symmetric(horizontal: extra));
    },
  );
}

/// Builds [wide] or [narrow] depending on the space the widget is given
/// (not the whole window), so it also works inside the sidebar's content area.
class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.narrow,
    required this.wide,
  });

  final WidgetBuilder narrow;
  final WidgetBuilder wide;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) =>
        Breakpoints.isWideWidth(constraints.maxWidth)
        ? wide(context)
        : narrow(context),
  );
}
