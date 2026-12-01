/// Shown for a moment at startup while Firebase restores the saved session.
///
/// Layer: features/auth/presentation. The router sends every route here
/// until the first auth state arrives, then on to Home or Sign In. Without
/// it, a signed-in user would see the sign-in screen flash on every launch.
library;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/logo_mark.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.background,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          LogoMark(size: 48, showStar: true),
          FCircularProgress(semanticsLabel: 'Loading'),
        ],
      ),
    ),
  );
}
