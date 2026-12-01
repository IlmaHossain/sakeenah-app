/// Favorites data access: the backend's `/favorites` endpoints.
///
/// Layer: data/repositories. The only code that knows the favorites URLs
/// and JSON shapes. `FavoritesController` calls it, and every heart in the
/// app goes through that controller. Screens depend on the interface, so
/// tests swap in a fake with no network.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../models/favorite_verse.dart';

abstract interface class FavoritesRepository {
  /// Everything the user has saved (`GET /favorites`).
  Future<List<FavoriteVerse>> getFavorites();

  /// Saves a verse (`POST /favorites`). [feelingLabel] is the feeling it
  /// was found under on Search; null when saved from Home ("GENERAL").
  Future<FavoriteVerse> addFavorite(String verseId, {String? feelingLabel});

  /// Unsaves by the favorite's own id (`DELETE /favorites/{id}`).
  Future<void> removeFavorite(String favoriteId);
}

class ApiFavoritesRepository implements FavoritesRepository {
  ApiFavoritesRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<FavoriteVerse>> getFavorites() async {
    final json = await _api.get('/favorites') as List<dynamic>;
    return [
      for (final f in json) FavoriteVerse.fromJson(f as Map<String, dynamic>),
    ];
  }

  @override
  Future<FavoriteVerse> addFavorite(
    String verseId, {
    String? feelingLabel,
  }) async {
    final json = await _api.post(
      '/favorites',
      data: {'verseId': verseId, 'feelingLabel': feelingLabel},
    );
    return FavoriteVerse.fromJson(json as Map<String, dynamic>);
  }

  @override
  Future<void> removeFavorite(String favoriteId) =>
      _api.delete('/favorites/${Uri.encodeComponent(favoriteId)}');
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>(
  (ref) => ApiFavoritesRepository(ref.watch(apiClientProvider)),
);
