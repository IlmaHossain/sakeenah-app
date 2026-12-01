/// The v1 feeling taxonomy (prompt §5.2), shared with the backend.
///
/// Layer: core/constants. Shown as chips on Home and Search, in this order.
/// Tapping one behaves exactly like typing that word into the search field.
/// Keep this list in sync with the backend if either side changes.
/// [feelingNoun] turns a matched label into the Search heading's wording.
library;

const feelings = <String>[
  'Anxious',
  'Grateful',
  'Hopeless',
  'Restless',
  'Hopeful',
  'Lonely',
];

const _nouns = {
  'anxious': 'anxiety',
  'grateful': 'gratitude',
  'hopeless': 'hopelessness',
  'restless': 'restlessness',
  'hopeful': 'hope',
  'lonely': 'loneliness',
};

/// "restless" becomes "restlessness", for "Verses matched to restlessness".
/// A label outside the taxonomy is returned lower-cased, as it is.
String feelingNoun(String label) =>
    _nouns[label.trim().toLowerCase()] ?? label.trim().toLowerCase();
