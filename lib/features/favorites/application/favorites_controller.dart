/// Favorites state: the single source of truth for every heart in the app.
///
/// Layer: features/favorites/application.
/// * [favoritesProvider] loads `GET /favorites` for the signed-in user and
///   owns save/unsave ([FavoritesController.toggle]). Home, Search and
///   Favorites all read it, so a heart tapped on any screen shows up
///   everywhere at once.
/// * Changes are **optimistic**: the heart flips immediately, then the
///   backend call runs. If the call fails, the change is undone and the
///   [ApiException] is rethrown so the screen can show a toast.
/// * [savedVerseIdsProvider] is the set of saved verse ids (filled hearts).
/// * [groupedFavoritesProvider] groups for the Favorites screen: one group
///   per feeling, groups ordered by their most recent save, newest verse
///   first inside each group, and "GENERAL" (no feeling) always last.
library;

import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../data/models/favorite_verse.dart';
import '../../../data/models/verse.dart';
import '../../../data/repositories/favorites_repository.dart';
import '../../auth/application/auth_controller.dart';

class FavoritesController extends AsyncNotifier<List<FavoriteVerse>> {
  /// Verse ids with a save/unsave request in flight. Extra taps on those
  /// hearts are ignored, so double taps can't create duplicates.
  final _busy = <String>{};

  @override
  Future<List<FavoriteVerse>> build() async {
    // Each account has its own favorites; signed out there's nothing to ask.
    final userId = ref.watch(currentUserProvider.select((user) => user?.id));
    _busy.clear();
    if (userId == null) return const [];
    return ref.watch(favoritesRepositoryProvider).getFavorites();
  }

  FavoritesRepository get _repo => ref.read(favoritesRepositoryProvider);

  /// Saves [verse] if it isn't saved, otherwise unsaves it. [feelingLabel]
  /// is only used when saving (null puts it in "GENERAL").
  ///
  /// Throws [ApiException] if the backend refuses (after undoing the
  /// change) or if favorites haven't loaded yet.
  Future<void> toggle(Verse verse, {String? feelingLabel}) async {
    final current = state.value;
    if (current == null || state.isLoading) {
      if (state.hasError) ref.invalidateSelf();
      throw ApiException(
        state.hasError
            ? "Couldn't load your favorites. Please try again."
            : 'Your favorites are still loading.',
      );
    }
    if (!_busy.add(verse.id)) return;
    try {
      final existing = current.where((f) => f.verse.id == verse.id).firstOrNull;
      if (existing == null) {
        await _save(verse, feelingLabel);
      } else {
        await _unsave(existing);
      }
    } finally {
      _busy.remove(verse.id);
    }
  }

  Future<void> _save(Verse verse, String? feelingLabel) async {
    // Shown straight away; swapped for the server's copy (real id) after.
    final pending = FavoriteVerse(
      id: '',
      verse: verse,
      feelingLabel: feelingLabel,
      savedAt: DateTime.now(),
    );
    _update((list) => [pending, ...list]);
    try {
      final saved = await _repo.addFavorite(
        verse.id,
        feelingLabel: feelingLabel,
      );
      _update((list) => [for (final f in list) f == pending ? saved : f]);
    } catch (_) {
      _update(
        (list) => [
          for (final f in list)
            if (f != pending) f,
        ],
      );
      rethrow;
    }
  }

  Future<void> _unsave(FavoriteVerse favorite) async {
    final index = state.requireValue.indexOf(favorite);
    _update(
      (list) => [
        for (final f in list)
          if (f != favorite) f,
      ],
    );
    try {
      await _repo.removeFavorite(favorite.id);
    } catch (_) {
      _update(
        (list) => [...list]..insert(math.min(index, list.length), favorite),
      );
      rethrow;
    }
  }

  /// Applies [change] to the loaded list, unless the provider was rebuilt
  /// (e.g. the user signed out) while a request was running.
  void _update(List<FavoriteVerse> Function(List<FavoriteVerse>) change) {
    if (!ref.mounted) return;
    final list = state.value;
    if (list != null) state = AsyncData(change(list));
  }
}

final favoritesProvider =
    AsyncNotifierProvider<FavoritesController, List<FavoriteVerse>>(
      FavoritesController.new,
      retry: (_, _) => null,
    );

/// Verse ids that are saved: a filled heart on any card.
final savedVerseIdsProvider = Provider<Set<String>>(
  (ref) => {
    for (final f in ref.watch(favoritesProvider).value ?? const []) f.verse.id,
  },
);

/// A feeling group on the Favorites screen.
typedef FavoriteGroup = ({String label, List<FavoriteVerse> items});

final groupedFavoritesProvider = Provider<List<FavoriteGroup>>((ref) {
  final newestFirst = [...?ref.watch(favoritesProvider).value]
    ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  final byLabel = <String, List<FavoriteVerse>>{};
  for (final f in newestFirst) {
    (byLabel[f.groupLabel] ??= []).add(f);
  }
  final general = byLabel.remove('GENERAL');
  return [
    for (final MapEntry(:key, :value) in byLabel.entries)
      (label: key, items: value),
    if (general != null) (label: 'GENERAL', items: general),
  ];
});
