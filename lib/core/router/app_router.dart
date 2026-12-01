/// App routing (go_router), exposed as a Riverpod provider.
///
/// Layer: core/router. Route map:
/// ```
/// /loading?from=...     SplashScreen        (while Firebase restores the session)
/// /sign-in              SignInScreen        (outside the shell)
/// ── shell (AppShell: sidebar or bottom bar) ──
/// /home                 HomeScreen          branch 0
/// /home/search?q=...    SearchScreen        branch 0 (deep-linkable on web)
/// /favorites            FavoritesScreen     branch 1
/// ```
/// `StatefulShellRoute.indexedStack` keeps each tab's state (scroll position,
/// nested pages) alive while switching tabs.
///
/// **Auth guard** ([_redirect]): signed-out users can only reach
/// `/sign-in`, and signed-in users are sent away from it. Until the first
/// auth event arrives, everything waits on `/loading`, which remembers the
/// requested URL in `from` so web deep links survive a page reload.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/models/app_user.dart';
import '../../features/auth/application/auth_controller.dart';
import '../../features/auth/presentation/sign_in_screen.dart';
import '../../features/auth/presentation/splash_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../shared/widgets/app_shell.dart';

/// Route paths, so screens never hardcode strings.
abstract final class AppRoutes {
  static const loading = '/loading';
  static const signIn = '/sign-in';
  static const home = '/home';
  static const search = '/home/search';
  static const favorites = '/favorites';

  /// `/home/search?q=<text>`: the search screen for a feeling or free text.
  static String searchFor(String text) =>
      Uri(path: search, queryParameters: {'q': text}).toString();
}

final routerProvider = Provider<GoRouter>((ref) {
  // Bridges Riverpod → go_router: re-run redirects whenever auth changes.
  final authChanges = ValueNotifier<AsyncValue<AppUser?>>(const AsyncLoading());
  ref
    ..listen(
      authStateProvider,
      (_, next) => authChanges.value = next,
      fireImmediately: true,
    )
    ..onDispose(authChanges.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: authChanges,
    redirect: (context, state) => _redirect(authChanges.value, state.uri),
    routes: [
      GoRoute(
        path: AppRoutes.loading,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(
          navigationShell: navigationShell,
          location: state.uri.path,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'search',
                    builder: (context, state) => SearchScreen(
                      query: state.uri.queryParameters['q'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.favorites,
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Pure redirect rule, kept separate so it's easy to read and test.
String? _redirect(AsyncValue<AppUser?> auth, Uri uri) {
  final path = uri.path;
  final onLoading = path == AppRoutes.loading;

  // Session not known yet: park on the splash, remembering the target.
  if (!auth.hasValue && !auth.hasError) {
    if (onLoading) return null;
    return Uri(
      path: AppRoutes.loading,
      queryParameters: {'from': uri.toString()},
    ).toString();
  }

  final signedIn = auth.value != null;
  if (!signedIn) return path == AppRoutes.signIn ? null : AppRoutes.signIn;

  if (onLoading) {
    final from = uri.queryParameters['from'];
    return (from == null || from.startsWith(AppRoutes.signIn))
        ? AppRoutes.home
        : from;
  }
  if (path == AppRoutes.signIn) return AppRoutes.home;
  return null;
}
