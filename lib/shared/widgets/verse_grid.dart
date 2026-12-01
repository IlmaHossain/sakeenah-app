/// Lays out verse cards in 1 or 2 columns, with **equal card heights per row**.
///
/// Layer: shared/widgets. Used by Home, Search and Favorites.
/// Cards in the same row are stretched to the height of the tallest one, so
/// a card with a short verse doesn't sit shorter than its neighbour on wide
/// screens. Single-column lists keep each card at its natural height.
library;

import 'package:flutter/widgets.dart';

class VerseGrid extends StatelessWidget {
  const VerseGrid({
    super.key,
    required this.children,
    this.columns = 1,
    this.gap = 18,
  });

  /// Usually `VerseCard`s.
  final List<Widget> children;
  final int columns;

  /// Space between cards, both across and down.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[
      for (var i = 0; i < children.length; i += columns)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              for (var j = i; j < i + columns; j++)
                // Empty slot keeps the last odd card half-width.
                Expanded(
                  child: j < children.length ? children[j] : const SizedBox(),
                ),
            ],
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: rows,
    );
  }
}
