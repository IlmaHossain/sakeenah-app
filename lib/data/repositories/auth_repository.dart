/// Authentication data access: Google sign-in through Firebase Auth.
///
/// Layer: data/repositories. The only code that talks to `firebase_auth`
/// and `google_sign_in`. Providers above it depend on the [AuthRepository]
/// interface, so tests can swap in a fake with no Firebase at all.
///
/// Platform split (prompt §2):
/// * **Web**: Firebase's own `signInWithPopup(GoogleAuthProvider())`.
/// * **Android/iOS**: `google_sign_in` shows the native account picker; its
///   Google ID token is exchanged for a Firebase credential.
///
/// Backend session ([AuthRepository.refreshBackendToken]): our API wants
/// its own JWT, obtained by sending the Firebase ID token to
/// `POST /auth/google`. `ApiClient` calls this on demand, before the first
/// request and again on a 401, so the exchange also happens for a Firebase
/// session restored at startup. A backend that's down never blocks sign-in;
/// Home just shows its retry state.
library;

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/network/api_client.dart';
import '../../core/network/token_storage.dart';
import '../models/app_user.dart';

abstract interface class AuthRepository {
  /// Emits the current user (or null) now and on every sign-in/sign-out.
  Stream<AppUser?> authStateChanges();

  /// Runs the Google flow. Returns null if the user closed the picker.
  Future<AppUser?> signInWithGoogle();

  Future<void> signOut();

  /// Trades the current Firebase ID token for a backend JWT
  /// (`POST /auth/google`), stores it, and returns it. Returns null if
  /// nobody is signed in.
  Future<String?> refreshBackendToken();
}

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this.tokenStorage,
    required this.api,
    fb.FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  }) : _auth = auth ?? fb.FirebaseAuth.instance,
       _google = googleSignIn ?? GoogleSignIn.instance;

  /// Holds the backend JWT; cleared on sign-out.
  final TokenStorage tokenStorage;

  /// The token-free client (`publicApiClientProvider`), only used for
  /// `POST /auth/google`.
  final ApiClient api;
  final fb.FirebaseAuth _auth;
  final GoogleSignIn _google;

  /// google_sign_in v7 must be initialized exactly once before use. Client
  /// IDs come from google-services.json (Android) and Info.plist (iOS).
  Future<void>? _googleInit;
  Future<void> _ensureGoogleInit() => _googleInit ??= _google.initialize();

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
    (user) => user == null ? null : AppUser.fromFirebase(user),
  );

  @override
  Future<AppUser?> signInWithGoogle() async {
    // Drop any JWT left over from a previous account *before* signing in:
    // the router reacts to the sign-in straight away, and Home's first
    // request then fetches a token for this user.
    await tokenStorage.clear();
    final fb.UserCredential credential;
    try {
      credential = kIsWeb ? await _signInWeb() : await _signInMobile();
    } on _Cancelled {
      return null;
    }
    final user = credential.user;
    return user == null ? null : AppUser.fromFirebase(user);
  }

  Future<fb.UserCredential> _signInWeb() async {
    try {
      return await _auth.signInWithPopup(fb.GoogleAuthProvider());
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        throw const _Cancelled();
      }
      rethrow;
    }
  }

  Future<fb.UserCredential> _signInMobile() async {
    await _ensureGoogleInit();
    final GoogleSignInAccount account;
    try {
      account = await _google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        throw const _Cancelled();
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    return _auth.signInWithCredential(
      fb.GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  @override
  Future<String?> refreshBackendToken() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    // A cached Firebase token the backend rejects (revoked, or minted for a
    // stale session) is replaced with a force-refreshed one, once.
    Future<Map<String, dynamic>> exchange({required bool forceRefresh}) async {
      final idToken = await user.getIdToken(forceRefresh);
      return await api.post(
        '/auth/google',
        data: {'idToken': idToken},
        authenticated: false,
      ) as Map<String, dynamic>;
    }

    Map<String, dynamic> json;
    try {
      json = await exchange(forceRefresh: false);
    } on ApiException catch (e) {
      if (e.statusCode != 401) rethrow;
      json = await exchange(forceRefresh: true);
    }
    final token = json['accessToken'] as String;
    await tokenStorage.write(token);
    return token;
  }

  @override
  Future<void> signOut() async {
    await tokenStorage.clear();
    if (!kIsWeb) {
      await _ensureGoogleInit();
      // So the account picker shows again next time.
      await _google.signOut();
    }
    await _auth.signOut();
  }
}

/// Internal signal: the user dismissed the Google picker/popup.
class _Cancelled implements Exception {
  const _Cancelled();
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(
    tokenStorage: ref.watch(tokenStorageProvider),
    api: ref.watch(publicApiClientProvider),
  ),
);
