/// Verse data access: the backend's `/verses/*` endpoints.
///
/// Layer: data/repositories. The only code that knows the verse URLs and
/// JSON shapes. Home reads [VerseRepository.getDefaultVerses] and Search
/// reads [VerseRepository.search]. Screens depend on the interface, so
/// tests swap in a fake with no network.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';
import '../models/verse.dart';
import '../models/verse_search_result.dart';

abstract interface class VerseRepository {
  /// Today's verses for Home (`GET /verses/default`, auth required).
  Future<List<Verse>> getDefaultVerses();

  /// Verses for free text or a chip word (`POST /verses/search`). The
  /// backend accepts 1–500 characters.
  Future<VerseSearchResult> search(String text);
}

class ApiVerseRepository implements VerseRepository {
  ApiVerseRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Verse>> getDefaultVerses() async {
    final json = await _api.get('/verses/default') as List<dynamic>;
    return [for (final v in json) Verse.fromJson(v as Map<String, dynamic>)];
  }

  @override
  Future<VerseSearchResult> search(String text) async {
    final json = await _api.post('/verses/search', data: {'text': text});
    return VerseSearchResult.fromJson(json as Map<String, dynamic>);
  }
}

final verseRepositoryProvider = Provider<VerseRepository>(
  (ref) => ApiVerseRepository(ref.watch(apiClientProvider)),
);
