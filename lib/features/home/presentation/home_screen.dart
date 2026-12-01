/// Home screen: greeting, feeling search, feeling chips, "Today's Verses".
///
/// Layer: features/home/presentation. Reads [homeVersesProvider] (live
/// `GET /verses/default`, with loading and "Try again" states),
/// [savedVerseIdsProvider] (the real favorites; a heart here saves to
/// "GENERAL" through `toggleFavorite`) and
/// [currentUserProvider] for the greeting. Searching or tapping a chip
/// navigates to `/home/search?q=…`.
///
/// Layouts (mockup artboards "Home" and "Home — Web"):
/// * **narrow**: greeting and avatar, full-width search, a horizontally
///   scrolling chip row, then the verse cards in a single column.
/// * **wide** (≥ 900px, beside the sidebar): a header row with the title on
///   the left and a 340px search field on the right, wrapping chips, and a
///   two-column card grid where cards in a row share the same height.
///
/// Both cap their width with `ReadableWidth` (centered 640px column on
/// tablets, 1040px beside the sidebar on big monitors).
///
/// The avatar is a button: it opens a sign-out dialog (the only sign-out
/// on phones; wide screens also have it in the sidebar).
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/verse.dart';
import '../../../shared/widgets/feeling_chip.dart';
import '../../../shared/widgets/feeling_search_field.dart';
import '../../../shared/widgets/section_heading.dart';
import '../../../shared/widgets/user_avatar.dart';
import '../../../shared/widgets/verse_card.dart';
import '../../../shared/widgets/verse_grid.dart';
import '../../auth/application/auth_controller.dart';
import '../../favorites/application/favorites_controller.dart';
import '../../favorites/presentation/toggle_favorite.dart';
import '../application/home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void search(String text) => context.go(AppRoutes.searchFor(text));
    return ColoredBox(
      color: AppColors.background,
      child: Breakpoints.isWide(context)
          ? _WideHome(onSearch: search)
          : _NarrowHome(onSearch: search),
    );
  }
}

class _NarrowHome extends ConsumerWidget {
  const _NarrowHome({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    const side = EdgeInsets.symmetric(horizontal: 20);

    return SafeArea(
      bottom: false,
      child: ReadableWidth(
        base: const EdgeInsets.only(top: 24, bottom: 32),
        maxWidth: Breakpoints.maxContentNarrow,
        builder: (context, padding) => ListView(
          padding: padding,
          children: [
            Padding(
              padding: side,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        Text('Assalamu Alaikum', style: AppText.caption),
                        Text(
                          user?.firstName ?? '',
                          style: AppText.sectionTitle.copyWith(fontSize: 20),
                        ),
                      ],
                    ),
                  ),
                  const _ProfileButton(),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Padding(
              padding: side,
              child: FeelingSearchField(onSubmit: onSearch),
            ),
            const SizedBox(height: 22),
            // The chip row pads itself so chips can scroll edge to edge.
            FeelingChipRow(onSelect: onSearch),
            const SizedBox(height: 22),
            const Padding(
              padding: side,
              child: SectionHeading(
                title: "Today's Verses",
                subtitle: 'Chosen to bring you peace',
              ),
            ),
            const SizedBox(height: 22),
            const Padding(padding: side, child: _VerseList(columns: 1)),
          ],
        ),
      ),
    );
  }
}

class _WideHome extends ConsumerWidget {
  const _WideHome({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return ReadableWidth(
      base: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
      maxWidth: Breakpoints.maxContentWide,
      builder: (context, padding) => ListView(
        padding: padding,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 24,
            runSpacing: 16,
            children: [
              SectionHeading(
                title: "Today's Verses",
                subtitle:
                    'Chosen to bring you peace${user == null ? '' : ', ${user.firstName}'}',
                large: true,
              ),
              SizedBox(
                width: 340,
                child: FeelingSearchField(onSubmit: onSearch),
              ),
            ],
          ),
          const SizedBox(height: 28),
          FeelingChipRow(onSelect: onSearch, wrap: true),
          const SizedBox(height: 28),
          const _VerseList(columns: 2),
        ],
      ),
    );
  }
}

/// Loading / error / data states for the default verses.
class _VerseList extends ConsumerWidget {
  const _VerseList({required this.columns});

  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final verses = ref.watch(homeVersesProvider);
    return switch (verses) {
      AsyncData(:final value) => _VerseGrid(verses: value, columns: columns),
      AsyncError(:final error) => _LoadError(
        reason: error is ApiException ? error.message : null,
        onRetry: () => ref.read(homeVersesProvider.notifier).reload(),
      ),
      _ => const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: FCircularProgress(semanticsLabel: "Loading today's verses"),
        ),
      ),
    };
  }
}

class _VerseGrid extends ConsumerWidget {
  const _VerseGrid({required this.verses, required this.columns});

  final List<Verse> verses;
  final int columns;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(savedVerseIdsProvider);
    final wide = columns > 1;
    return VerseGrid(
      columns: columns,
      gap: wide ? 18 : 22,
      children: [
        for (final verse in verses)
          VerseCard(
            verse: verse,
            saved: saved.contains(verse.id),
            // No feeling context on Home, so it's saved as "GENERAL".
            onToggleSaved: () => toggleFavorite(context, ref, verse),
            arabicSize: wide ? 24 : 22,
            padding: EdgeInsets.all(wide ? 22 : 18),
          ),
      ],
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.reason, required this.onRetry});

  /// The API's explanation, e.g. "Couldn't reach the server…".
  final String? reason;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      spacing: 12,
      children: [
        Text(
          "Couldn't load today's verses.",
          textAlign: TextAlign.center,
          style: AppText.body,
        ),
        if (reason != null)
          Text(reason!, textAlign: TextAlign.center, style: AppText.caption),
        FButton(
          variant: FButtonVariant.outline,
          mainAxisSize: MainAxisSize.min,
          onPress: onRetry,
          child: const Text('Try again'),
        ),
      ],
    ),
  );
}

/// 44px avatar in the greeting. Tapping it offers sign-out.
class _ProfileButton extends ConsumerWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    return FTappable(
      semanticsLabel: 'Profile',
      onPress: () => _showAccountDialog(context, ref),
      builder: (context, _, _) => UserAvatar(
        name: user?.name ?? '',
        photoUrl: user?.photoUrl,
        size: 44,
      ),
    );
  }

  void _showAccountDialog(BuildContext context, WidgetRef ref) {
    final user = ref.read(currentUserProvider);
    showFDialog<void>(
      context: context,
      builder: (context, style, animation) => FDialog(
        animation: animation,
        semanticsLabel: 'Account',
        builder: (context, style) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(user?.name ?? '', style: AppText.sectionTitle),
              Text(user?.email ?? '', style: AppText.caption),
              const SizedBox(height: 16),
              FButton(
                onPress: () {
                  Navigator.of(context).pop();
                  ref.read(authControllerProvider.notifier).signOut();
                },
                prefix: const Icon(FLucideIcons.logOut),
                child: const Text('Sign out'),
              ),
              FButton(
                variant: FButtonVariant.outline,
                onPress: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
