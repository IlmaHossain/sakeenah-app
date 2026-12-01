/// What `POST /verses/search` returns: the feeling the backend matched the
/// text to, plus the verses for that feeling (prompt §7).
///
/// Layer: data/models. Built by `VerseRepository.search` and shown on the
/// Search screen. [feelingLabel] decides which chip is highlighted, the
/// "Verses matched to …" heading, and the group a verse is
/// saved under.
library;

import 'verse.dart';

class VerseSearchResult {
  const VerseSearchResult({required this.feelingLabel, required this.verses});

  /// The matched feeling, e.g. "restless". It can be a word outside the six
  /// chips, or "general", when the text didn't match a known feeling.
  final String feelingLabel;
  final List<Verse> verses;

  factory VerseSearchResult.fromJson(Map<String, dynamic> json) =>
      VerseSearchResult(
        feelingLabel: json['feelingLabel'] as String,
        verses: [
          for (final v in json['verses'] as List<dynamic>)
            Verse.fromJson(v as Map<String, dynamic>),
        ],
      );
}
