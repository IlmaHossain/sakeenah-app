/// Round avatar for the signed-in user: their Google photo, or the first
/// letter of their name on a soft-emerald circle.
///
/// Layer: shared/widgets. Used in the sidebar account row and on Home's
/// greeting. It's decorative next to the user's name, so it's excluded
/// from semantics; wrap it in a labelled button when it's tappable.
library;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.photoUrl,
    this.size = 36,
  });

  final String name;
  final String? photoUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        style: TextStyle(
          fontFamily: AppFonts.ui,
          fontSize: size * 0.38,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: const BoxDecoration(
          color: AppColors.softAccent,
          shape: BoxShape.circle,
        ),
        child: photoUrl == null
            ? initial
            : Image.network(
                photoUrl!,
                fit: BoxFit.cover,
                // Offline or blocked photo → fall back to the initial.
                errorBuilder: (_, _, _) => initial,
              ),
      ),
    );
  }
}
