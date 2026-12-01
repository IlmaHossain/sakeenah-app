/// Home's state: today's default verses.
///
/// Layer: features/home/application.
/// * [homeVersesProvider] loads the default verses from the backend through
///   `VerseRepository.getDefaultVerses()` (`GET /verses/default`). It
///   reloads when a different user signs in. A failure shows Home's
///   "Try again" state, with no automatic retries, so a backend that's down
///   shows up straight away.
///
/// Which verses are saved (the hearts) comes from `favoritesProvider`,
/// shared with Search and Favorites.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/verse.dart';
import '../../../data/repositories/verse_repository.dart';
import '../../auth/application/auth_controller.dart';

class HomeVersesController extends AsyncNotifier<List<Verse>> {
  @override
  Future<List<Verse>> build() async {
    // Each account gets its own fetch (and its own token); signed out
    // there's nothing to ask for.
    final userId = ref.watch(currentUserProvider.select((user) => user?.id));
    if (userId == null) return const [];
    return ref.watch(verseRepositoryProvider).getDefaultVerses();
  }

  /// The "Try again" button.
  void reload() => ref.invalidateSelf();
}

final homeVersesProvider =
    AsyncNotifierProvider<HomeVersesController, List<Verse>>(
      HomeVersesController.new,
      retry: (_, _) => null,
    );
