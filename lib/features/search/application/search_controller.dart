/// Search state: the results for one search text.
///
/// Layer: features/search/application. [searchResultsProvider] is keyed by
/// the text in the URL (`/home/search?q=…`), so each search, chip tap, or
/// browser back/forward step has its own loading/data/error state. It's
/// auto-disposed, so leaving Search and searching again fetches fresh
/// results. A failure shows the screen's "Try again" state straight away,
/// with no automatic retries (the same policy as Home).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/verse_search_result.dart';
import '../../../data/repositories/verse_repository.dart';
import '../../auth/application/auth_controller.dart';

final searchResultsProvider = FutureProvider.autoDispose
    .family<VerseSearchResult, String>((ref, text) {
      // Results belong to the signed-in account.
      ref.watch(currentUserProvider.select((user) => user?.id));
      return ref.watch(verseRepositoryProvider).search(text);
    }, retry: (_, _) => null);
