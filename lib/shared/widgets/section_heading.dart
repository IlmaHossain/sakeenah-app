/// A section title with an optional caption underneath, for example
/// "Today's Verses / Chosen to bring you peace".
///
/// Layer: shared/widgets. Used on Home and Favorites. Marked as a semantic header so screen readers can jump between
/// sections.
library;

import 'package:flutter/widgets.dart';

import '../../core/theme/app_typography.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.large = false,
  });

  final String title;
  final String? subtitle;

  /// 26px title for the wide layout, 18px otherwise.
  final bool large;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: large ? 4 : 2,
      children: [
        Text(
          title,
          style: AppText.sectionTitle.copyWith(fontSize: large ? 26 : 18),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: AppText.caption.copyWith(fontSize: large ? 14 : 13),
          ),
      ],
    ),
  );
}
