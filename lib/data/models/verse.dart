/// A Quran verse as returned by the backend (prompt §6 / §7).
///
/// Layer: data/models. Plain immutable data with JSON parsing. Shown by
/// `VerseCard` on Home, Search and Favorites. The backend's `VerseOut`
/// sends the English text as `translationEn` and its `id` is a UUID.
library;

class Verse {
  const Verse({
    required this.id,
    required this.surahName,
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    required this.translation,
    this.feelingTags = const [],
  });

  final String id;

  /// Transliterated surah name, e.g. "Al-Inshirah".
  final String surahName;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;

  /// English translation (`translationEn` in the JSON).
  final String translation;

  /// Feelings this verse is matched to, e.g. `["anxious", "hopeless"]`.
  /// The backend doesn't send these today, so it's usually empty.
  final List<String> feelingTags;

  /// "SURAH AL-INSHIRAH · 94:6" — the reference line on a card.
  String get reference =>
      'SURAH ${surahName.toUpperCase()} · $surahNumber:$ayahNumber';

  factory Verse.fromJson(Map<String, dynamic> json) => Verse(
    id: json['id'] as String,
    surahName: json['surahName'] as String,
    surahNumber: json['surahNumber'] as int,
    ayahNumber: json['ayahNumber'] as int,
    arabicText: json['arabicText'] as String,
    translation: json['translationEn'] as String,
    feelingTags: [...?(json['feelingTags'] as List?)?.cast<String>()],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'surahName': surahName,
    'surahNumber': surahNumber,
    'ayahNumber': ayahNumber,
    'arabicText': arabicText,
    'translationEn': translation,
    'feelingTags': feelingTags,
  };
}
