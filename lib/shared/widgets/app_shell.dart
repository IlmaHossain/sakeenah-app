/// The persistent frame around the signed-in screens (Home, Search, Favorites).
///
/// Layer: shared/widgets. Built by the router's `StatefulShellRoute`, which
/// hands it the [StatefulNavigationShell] (the current tab's page plus a way
/// to switch tabs). Picks a layout from [Breakpoints]:
/// * **wide** (≥ 900px): forui `FSidebar` on the left with the logo, the
///   Home/Favorites items and an account row (with sign-out) at the bottom.
///   The page sits beside it.
/// * **narrow**: the page full-width with a forui `FBottomNavigationBar`.
///   The bar is hidden on the search route so search can take over the
///   whole screen (it has its own back button).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../features/auth/application/auth_controller.dart';
import 'logo_mark.dart';
import 'user_avatar.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.location,
  });

  final StatefulNavigationShell navigationShell;

  /// Current path, used to hide the bottom bar on full-screen routes.
  final String location;

  void _selectTab(int index) => navigationShell.goBranch(
    index,
    // Tapping the active tab again pops back to that tab's root.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final wide = Breakpoints.isWide(context);
    final index = navigationShell.currentIndex;
    final hideBottomBar = location.startsWith(AppRoutes.search);

    return FScaffold(
      childPad: false,
      sidebar: wide ? _Sidebar(index: index, onSelect: _selectTab) : null,
      footer: wide || hideBottomBar
          ? null
          : FBottomNavigationBar(
              index: index,
              onChange: _selectTab,
              children: const [
                FBottomNavigationBarItem(
                  icon: Icon(FLucideIcons.house),
                  label: Text('Home'),
                ),
                FBottomNavigationBarItem(
                  icon: Icon(FLucideIcons.heart),
                  label: Text('Favorites'),
                ),
              ],
            ),
      child: navigationShell,
    );
  }
}

/// Mockup nav items: white when idle (forui defaults to the cream page
/// color), soft-emerald fill with emerald 600 text/icon when selected.
final _navItemStyle = FSidebarItemStyleDelta.delta(
  backgroundColor: FVariantsValueDelta.delta([
    FVariantValueDeltaOperation.base(AppColors.surface),
  ]),
  textStyle: FVariantsDelta.delta([
    FVariantOperation.exact(
      {FTappableVariant.selected},
      const TextStyleDelta.delta(
        color: AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
    ),
  ]),
  iconStyle: FVariantsDelta.delta([
    FVariantOperation.exact({
      FTappableVariant.selected,
    }, const IconThemeDataDelta.delta(color: AppColors.primary)),
  ]),
);

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => FSidebar(
    header: Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const LogoMark(size: 28),
          const SizedBox(width: 10),
          Text('Sakeenah', style: AppText.wordmark(18)),
        ],
      ),
    ),
    footer: const _AccountRow(),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          spacing: 4,
          children: [
            FSidebarItem(
              style: _navItemStyle,
              icon: const Icon(FLucideIcons.house),
              label: const Text('Home'),
              selected: index == 0,
              onPress: () => onSelect(0),
            ),
            FSidebarItem(
              style: _navItemStyle,
              icon: const Icon(FLucideIcons.heart),
              label: const Text('Favorites'),
              selected: index == 1,
              onPress: () => onSelect(1),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Avatar + name + sign-out button at the bottom of the sidebar.
class _AccountRow extends ConsumerWidget {
  const _AccountRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final name = user?.name ?? '';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          UserAvatar(name: name, photoUrl: user?.photoUrl),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              name,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          FButton.icon(
            variant: FButtonVariant.ghost,
            semanticsLabel: 'Sign out',
            onPress: () => ref.read(authControllerProvider.notifier).signOut(),
            child: const Icon(
              FLucideIcons.logOut,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
