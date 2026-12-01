/// Storage for the **backend's** access token (JWT).
///
/// Layer: core/network. Firebase keeps its own sign-in session across
/// restarts, so this is only for the token our FastAPI backend issues from
/// `POST /auth/google` (wired in Step 4). The rest of the app depends on the
/// [TokenStorage] interface and never cares which platform it runs on:
/// * Android/iOS → [SecureTokenStorage] (Keychain / Keystore).
/// * Web → [PrefsTokenStorage] (`shared_preferences`, i.e. localStorage).
///   `flutter_secure_storage` has no truly secure backing on web, so we
///   don't pretend it does.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

abstract interface class TokenStorage {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

const _key = 'sakeenah.accessToken';

/// Keychain (iOS) / EncryptedSharedPreferences-backed Keystore (Android).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

/// Browser localStorage via `shared_preferences` (web only).
class PrefsTokenStorage implements TokenStorage {
  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(_key);

  @override
  Future<void> write(String token) async =>
      (await SharedPreferences.getInstance()).setString(_key, token);

  @override
  Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => kIsWeb ? PrefsTokenStorage() : SecureTokenStorage(),
);
