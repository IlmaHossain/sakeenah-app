/// The one HTTP client for the Sakeenah backend (prompt §7).
///
/// Layer: core/network. Only repositories (`AuthRepository`,
/// `VerseRepository`, `FavoritesRepository`) call it.
/// Nothing above them touches `dio`.
///
/// * **Base URL** is the hosted backend on every platform and build mode.
///   `--dart-define=API_BASE_URL=...` overrides it (e.g. a local backend).
/// * **Auth**: every request carries `Authorization: Bearer <backend JWT>`.
///   If there's no stored token yet (first launch, or a Firebase session
///   restored from before Step 4), or the backend answers 401 (expired
///   token), [_AuthInterceptor] asks for a fresh one through
///   [ApiClient.refreshToken], which trades the Firebase ID token at
///   `POST /auth/google`. The failed request is then retried once.
/// * **Errors** come back as [ApiException] with a message that's safe to
///   show.
library;

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/auth_repository.dart';
import 'token_storage.dart';

/// Where the backend lives for this build: the hosted server on every
/// platform and build mode. Override with `--dart-define=API_BASE_URL=...`
/// (e.g. `http://10.0.2.2:8000` for a local backend on the Android emulator).
String resolveApiBaseUrl() {
  const fromDefine = String.fromEnvironment('API_BASE_URL');
  if (fromDefine.isNotEmpty) return fromDefine;
  return 'https://sakeenah-tv6m.onrender.com';
}

/// A failed backend call, with a message the UI can show as-is.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// null when the server was never reached (offline, wrong host, CORS).
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  ApiClient({
    required String baseUrl,
    required this.tokenStorage,
    required this.refreshToken,
    HttpClientAdapter? adapter,
  }) : _dio = Dio(
         BaseOptions(
           baseUrl: baseUrl,
           // Generous because the hosted backend (Render free tier) can take
           // up to a minute to wake after being idle.
           connectTimeout: const Duration(seconds: 60),
           receiveTimeout: const Duration(seconds: 60),
           contentType: Headers.jsonContentType,
           responseType: ResponseType.json,
         ),
       ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
    _dio.interceptors.add(_AuthInterceptor(this));
  }

  final Dio _dio;
  final TokenStorage tokenStorage;

  /// Gets and stores a new backend JWT, or returns null when nobody is
  /// signed in. Supplied by the auth layer.
  final Future<String?> Function() refreshToken;

  /// Shared by concurrent requests so they trigger only one exchange.
  Future<String?>? _refreshing;

  Future<String?> _refreshOnce() =>
      _refreshing ??= refreshToken().whenComplete(() => _refreshing = null);

  Future<dynamic> get(String path) => _send(() => _dio.get<dynamic>(path));

  /// [authenticated] false sends no token and never refreshes. Only
  /// `POST /auth/google` uses it.
  Future<dynamic> post(
    String path, {
    Object? data,
    bool authenticated = true,
  }) => _send(
    () => _dio.post<dynamic>(
      path,
      data: data,
      options: Options(extra: {_skipAuth: !authenticated}),
    ),
  );

  Future<void> delete(String path) => _send(() => _dio.delete<dynamic>(path));

  Future<dynamic> _send(Future<Response<dynamic>> Function() call) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      // The friendly message hides the cause; keep it in the debug console.
      if (kDebugMode) {
        debugPrint(
          'API ${e.requestOptions.method} ${e.requestOptions.uri} failed: ${e.error ?? e.message}',
        );
      }
      throw _toApiException(e);
    }
  }
}

const _skipAuth = 'skipAuth';
const _retried = 'retried';

class _AuthInterceptor extends Interceptor {
  _AuthInterceptor(this._client);

  final ApiClient _client;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[_skipAuth] == true) return handler.next(options);
    try {
      final token =
          await _client.tokenStorage.read() ?? await _client._refreshOnce();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    } on DioException catch (e) {
      handler.reject(e);
    } catch (e) {
      handler.reject(DioException(requestOptions: options, error: e));
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        options.extra[_skipAuth] == true ||
        options.extra[_retried] == true) {
      return handler.next(err);
    }
    try {
      // Home loads verses and favorites together, so two requests can fail
      // with the same expired token. If the stored token already differs
      // from the one this request sent, another request refreshed it:
      // just retry with it rather than wiping it and exchanging again.
      final stored = await _client.tokenStorage.read();
      final sent = options.headers['Authorization'];
      if (stored == null || 'Bearer $stored' == sent) {
        await _client.tokenStorage.clear();
        if (await _client._refreshOnce() == null) return handler.next(err);
      }
      // A copy, so the failed request stays as it was. onRequest attaches
      // the fresh token on the way out again.
      final retry = options.copyWith(
        headers: {...options.headers},
        extra: {...options.extra, _retried: true},
      );
      handler.resolve(await _client._dio.fetch<dynamic>(retry));
    } on DioException catch (e) {
      handler.next(e);
    } catch (_) {
      handler.next(err);
    }
  }
}

ApiException _toApiException(DioException e) {
  // An ApiException thrown while refreshing the token passes straight up.
  if (e.error case final ApiException inner) return inner;
  final status = e.response?.statusCode;
  if (status == null) {
    return ApiException(switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => 'The server took too long to respond.',
      _ => "Couldn't reach the server. Check your connection.",
    });
  }
  // FastAPI puts a readable reason in "detail" (a string for HTTPException).
  final detail = switch (e.response?.data) {
    {'detail': final String d} => d,
    _ => null,
  };
  return ApiException(
    detail ??
        switch (status) {
          401 || 403 => 'Your session has expired. Please sign in again.',
          >= 500 => 'Something went wrong on our side. Please try again.',
          _ => 'Request failed ($status).',
        },
    statusCode: status,
  );
}

/// The client every repository uses. It refreshes its token through the
/// auth repository, so the auth repository must NOT use this client
/// (Riverpod would report a circular dependency on the first refresh);
/// it uses [publicApiClientProvider] instead.
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: resolveApiBaseUrl(),
    tokenStorage: ref.watch(tokenStorageProvider),
    refreshToken: () => ref.read(authRepositoryProvider).refreshBackendToken(),
  ),
);

/// A client that never refreshes tokens, for `POST /auth/google` (the call
/// that *gets* the token). Keeps the provider graph one-way:
/// apiClient → authRepository → publicApiClient.
final publicApiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    baseUrl: resolveApiBaseUrl(),
    tokenStorage: ref.watch(tokenStorageProvider),
    refreshToken: () async => null,
  ),
);
