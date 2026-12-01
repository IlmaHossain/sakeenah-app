/// Auth state for the UI.
///
/// Layer: features/auth/application. Two providers:
/// * [authStateProvider]: who is signed in, as a stream. The router redirects
///   on it, and screens read the user's name and photo from it.
/// * [authControllerProvider]: the sign-in and sign-out *actions*, with
///   their loading and error state, so the sign-in button can show a
///   spinner or an error message.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/app_user.dart';
import '../../../data/repositories/auth_repository.dart';

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Convenience: the signed-in user, or null while loading or signed out.
final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authStateProvider).value,
);

class AuthController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  /// Starts Google sign-in. Navigation happens automatically: the router
  /// sees [authStateProvider] change and redirects to Home.
  Future<void> signInWithGoogle() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(authRepositoryProvider).signInWithGoogle(),
    );
  }

  Future<void> signOut() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(ref.read(authRepositoryProvider).signOut);
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, void>(
  AuthController.new,
);
