/// A verse the user saved, plus the feeling it was saved under (prompt §6).
///
/// Layer: data/models. Favorites are grouped by [feelingLabel]; verses
/// saved from Home's defaults have no feeling and go in "GENERAL". Parsed
/// from the backend's `FavoriteOut` (`GET /favorites`, `POST /favorites`).
library;

import 'verse.dart';

class FavoriteVerse {
  const FavoriteVerse({
    required this.id,
    required this.verse,
    required this.savedAt,
    this.feelingLabel,
  });

  /// The favorite's own id (used by `DELETE /favorites/{id}`), not the verse id.
  final String id;
  final Verse verse;

  /// null (or "general") means saved without a feeling search.
  final String? feelingLabel;
  final DateTime savedAt;

  /// Group header shown on the Favorites screen, e.g. "RESTLESS".
  String get groupLabel {
    final label = feelingLabel?.trim();
    return (label == null || label.isEmpty || label.toLowerCase() == 'general')
        ? 'GENERAL'
        : label.toUpperCase();
  }

  factory FavoriteVerse.fromJson(Map<String, dynamic> json) => FavoriteVerse(
    id: json['id'] as String,
    verse: Verse.fromJson(json['verse'] as Map<String, dynamic>),
    feelingLabel: json['feelingLabel'] as String?,
    savedAt: DateTime.parse(json['savedAt'] as String),
  );
}
