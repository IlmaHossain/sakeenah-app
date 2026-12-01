/// Pill-shaped feeling chip ("Anxious", "Grateful", …) plus the chip row.
///
/// Layer: shared/widgets. Built on forui's `FTappable` primitive, so it gets
/// forui's press, hover and focus handling and keyboard support. forui has
/// no chip widget, so the pill look from the mockup is drawn here.
/// * unselected: beige `chipBackground`, body-colored 13px/500 text.
/// * selected: emerald fill, white 13px/600 text (used on Search).
library;

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/constants/feelings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

class FeelingChip extends StatelessWidget {
  const FeelingChip({
    super.key,
    required this.label,
    required this.onPress,
    this.selected = false,
  });

  final String label;
  final VoidCallback onPress;
  final bool selected;

  @override
  Widget build(BuildContext context) => FTappable(
    onPress: onPress,
    selected: selected,
    semanticsLabel: 'Feeling: $label',
    builder: (context, variants, _) {
      final hovered =
          variants.contains(FTappableVariant.hovered) ||
          variants.contains(FTappableVariant.pressed);
      return AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : hovered
              ? AppColors.border
              : AppColors.chipBackground,
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.ui,
            fontSize: 13,
            height: 1,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.onPrimary : AppColors.textBody,
          ),
        ),
      );
    },
  );
}

/// All v1 feelings as chips: a horizontal scroller on phones, wrapping
/// rows in the wide layout.
class FeelingChipRow extends StatelessWidget {
  const FeelingChipRow({
    super.key,
    required this.onSelect,
    this.selected,
    this.wrap = false,
  });

  final ValueChanged<String> onSelect;

  /// Feeling to highlight (case-insensitive), if any.
  final String? selected;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final chips = [
      for (final f in feelings)
        FeelingChip(
          label: f,
          selected: f.toLowerCase() == selected?.toLowerCase(),
          onPress: () => onSelect(f),
        ),
    ];
    if (wrap) return Wrap(spacing: 10, runSpacing: 10, children: chips);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Lets chips scroll edge-to-edge while lining up with the page padding.
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(spacing: 10, children: chips),
    );
  }
}
