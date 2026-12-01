/// Favorites screen: saved verses grouped by the feeling they were saved
/// under, with a "GENERAL" group for verses saved from Home.
///
/// Layer: features/favorites/presentation. Reads [favoritesProvider] for
/// the loading and error states and [groupedFavoritesProvider] for the
/// groups (live `GET /favorites`). Tapping a filled heart unsaves the verse
/// (`DELETE /favorites/{id}`), and the group disappears when it empties.
/// Verses saved on Home or Search appear here right away.
///
/// Layout (mockup artboards "Favorites" and "Favorites — Web"):
/// * **narrow**: title and caption, then each group as a pill badge
///   ("RESTLESS") above its cards in one column.
/// * **wide** (≥ 900px): the same groups with cards in a two-column grid
///   (equal heights per row), beside the sidebar.
///
/// Both cap their width with `ReadableWidth`, as on Home.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/section_heading.dart';
import '../../../shared/widgets/verse_card.dart';
import '../../../shared/widgets/verse_grid.dart';
import '../../../core/network/api_client.dart';
import '../application/favorites_controller.dart';
import 'toggle_favorite.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = Breakpoints.isWide(context);
    final favorites = ref.watch(favoritesProvider);
    final groups = ref.watch(groupedFavoritesProvider);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: ReadableWidth(
          base: wide
              ? const EdgeInsets.symmetric(horizontal: 48, vertical: 40)
              : const EdgeInsets.fromLTRB(20, 24, 20, 32),
          // The 20px sides are part of the phone column's 640px.
          maxWidth: wide
              ? Breakpoints.maxContentWide
              : Breakpoints.maxContentNarrow - 40,
          builder: (context, padding) => ListView(
            padding: padding,
            children: [
              SectionHeading(
                title: 'Favorites',
                subtitle: "Verses you've saved, by feeling",
                large: true,
              ),
              SizedBox(height: wide ? 32 : 24),
              ...switch (favorites) {
                AsyncData() when groups.isEmpty => [const _EmptyFavorites()],
                AsyncData() => [
                  for (final group in groups) ...[
                    _FavoriteGroupSection(group: group, wide: wide),
                    SizedBox(height: wide ? 32 : 24),
                  ],
                ],
                AsyncError(:final error) => [
                  _LoadError(
                    reason: error is ApiException ? error.message : null,
                    onRetry: () => ref.invalidate(favoritesProvider),
                  ),
                ],
                _ => [
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: FCircularProgress(
                        semanticsLabel: 'Loading your favorites',
                      ),
                    ),
                  ),
                ],
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _FavoriteGroupSection extends ConsumerWidget {
  const _FavoriteGroupSection({required this.group, required this.wide});

  final FavoriteGroup group;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      Semantics(
        header: true,
        label: '${group.label} group',
        child: FBadge(
          variant: FBadgeVariant.secondary,
          child: Text(
            group.label,
            style: const TextStyle(
              fontFamily: AppFonts.ui,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
      VerseGrid(
        columns: wide ? 2 : 1,
        gap: wide ? 18 : 12,
        children: [
          for (final favorite in group.items)
            VerseCard(
              verse: favorite.verse,
              saved: true,
              onToggleSaved: () => toggleFavorite(context, ref, favorite.verse),
              arabicSize: wide ? 24 : 22,
              padding: EdgeInsets.all(wide ? 22 : 18),
            ),
        ],
      ),
    ],
  );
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
          "Couldn't load your favorites.",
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

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48),
    child: Column(
      spacing: 12,
      children: [
        const Icon(FLucideIcons.heart, size: 32, color: AppColors.iconMuted),
        Text('No saved verses yet', style: AppText.sectionTitle),
        Text(
          'Tap the heart on any verse to keep it here.',
          textAlign: TextAlign.center,
          style: AppText.body,
        ),
      ],
    ),
  );
}
