/// Search results: verses for a feeling the user typed or tapped.
///
/// Layer: features/search/presentation. The search text comes from the
/// `?q=` query parameter (see `app_router.dart`), so `/home/search?q=restless`
/// opens straight onto results on web, and browser back/forward walks
/// through past searches. Results come from [searchResultsProvider]
/// (`POST /verses/search`). Searching again or tapping another chip
/// replaces the URL's text, and the screen follows.
///
/// The field starts as one line and grows to 5 when the user adds lines
/// (Enter). An "Ask AI" button on the same row runs the search; back
/// button, field and button are vertically centered together, and AI is named throughout: the
/// prompt, the loading text, an "AI" badge on the results heading and a
/// "Matched by AI" note under the cards. Chip taps still search at once.
///
/// States, each explicit (prompt §11): a prompt when there's no text yet,
/// a spinner while loading, "No verses found for that feeling — try
/// another word" when the list is empty, and the API's reason plus
/// "Try again" on error.
///
/// Layout (mockup artboards "Search" and "Search — Web"):
/// * **narrow**: takes over the screen (no tab bar): round back button
///   beside the search field (with a clear button), a horizontally
///   scrolling chip row with the matched feeling highlighted, the
///   "Verses matched to …" heading with a count, then one column of cards.
/// * **wide** (≥ 900px): inside the sidebar layout. The field is capped at
///   480px, chips wrap, and cards sit in a two-column grid.
///
/// Both cap their width with `ReadableWidth`, as on Home.
///
/// Hearts read the shared favorites, so a verse saved anywhere shows a
/// filled heart here. Saving from Search stores the matched feeling, which
/// becomes the verse's group on the Favorites screen.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/feelings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../data/models/verse_search_result.dart';
import '../../../shared/widgets/feeling_chip.dart';
import '../../../shared/widgets/feeling_search_field.dart';
import '../../../shared/widgets/verse_card.dart';
import '../../../shared/widgets/verse_grid.dart';
import '../../favorites/application/favorites_controller.dart';
import '../../favorites/presentation/toggle_favorite.dart';
import '../application/search_controller.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, required this.query});

  /// The feeling or free text the user searched for (already trimmed by
  /// the field; may be empty when the URL has no `q`).
  final String query;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _controller = TextEditingController(text: _text);

  /// The URL's text, trimmed, and capped in case a hand-typed URL skipped
  /// the field's 500-character limit.
  String get _text {
    final trimmed = widget.query.trim();
    return trimmed.length > 500 ? trimmed.substring(0, 500) : trimmed;
  }

  @override
  void didUpdateWidget(SearchScreen old) {
    super.didUpdateWidget(old);
    // A chip tap or browser back/forward step changes the URL's text.
    if (old.query != widget.query) _controller.text = _text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String value) {
    final text = value.trim();
    if (text.isNotEmpty) context.go(AppRoutes.searchFor(text));
  }

  @override
  Widget build(BuildContext context) {
    final wide = Breakpoints.isWide(context);
    final text = _text;
    final results = text.isEmpty
        ? null
        : ref.watch(searchResultsProvider(text));

    // Highlight the matched feeling once known; until then, the chip the
    // user tapped (if the text is a chip word).
    final highlighted = results?.value?.feelingLabel ?? text;
    final loading = results != null && results.isLoading;

    final field = FeelingSearchField(
      controller: _controller,
      clearable: true,
      multiline: true,
      hint: 'How are you feeling?',
      onSubmit: _search,
    );
    final askAi = _AskAiButton(
      controller: _controller,
      loading: loading,
      onPress: () => _search(_controller.text),
    );
    final side = EdgeInsets.symmetric(horizontal: wide ? 0 : 20);

    final body = <Widget>[
      if (wide)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              spacing: 12,
              children: [
                Expanded(child: field),
                askAi,
              ],
            ),
          ),
        )
      else ...[
        // The back button gets its own row, so the field and the Ask AI
        // button below get the full width.
        Padding(
          padding: side,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: _BackButton(onPress: () => context.go(AppRoutes.home)),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: side,
          child: Row(
            spacing: 8,
            children: [
              Expanded(child: field),
              askAi,
            ],
          ),
        ),
      ],
      SizedBox(height: wide ? 24 : 20),
      // On phones the chip row pads itself so chips scroll edge to edge.
      FeelingChipRow(onSelect: _search, selected: highlighted, wrap: wide),
      SizedBox(height: wide ? 24 : 20),
      Padding(
        padding: side,
        child: switch (results) {
          null => const _Message(
            icon: FLucideIcons.search,
            title: 'Ask AI how you feel',
            body:
                'Describe it in a few words or sentences, then tap Ask AI. '
                'Or pick a feeling above.',
          ),
          AsyncData(:final value) => _Results(result: value, wide: wide),
          AsyncError(:final error) => _SearchError(
            reason: error is ApiException ? error.message : null,
            onRetry: () => ref.invalidate(searchResultsProvider(text)),
          ),
          _ => const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Column(
              spacing: 14,
              children: [
                FCircularProgress(semanticsLabel: 'Finding verses'),
                Text('AI is finding verses for you…', style: AppText.body),
              ],
            ),
          ),
        },
      ),
    ];

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        // Phones have no tab bar here, so keep clear of the home indicator.
        bottom: !wide,
        child: ReadableWidth(
          base: wide
              ? const EdgeInsets.symmetric(horizontal: 48, vertical: 40)
              : const EdgeInsets.only(top: 24, bottom: 32),
          maxWidth: wide
              ? Breakpoints.maxContentWide
              : Breakpoints.maxContentNarrow,
          builder: (context, padding) =>
              ListView(padding: padding, children: body),
        ),
      ),
    );
  }
}

/// The "Ask AI" button beside the field. Disabled while the box is blank;
/// shows a white spinner in place of the label while a search is loading
/// (the button keeps its width).
class _AskAiButton extends StatelessWidget {
  const _AskAiButton({
    required this.controller,
    required this.loading,
    required this.onPress,
  });

  final TextEditingController controller;
  final bool loading;
  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final blank = controller.text.trim().isEmpty;
      // While loading, the label stays laid out but invisible under a white
      // spinner, so the button keeps its width. It also stays enabled-looking
      // (green); a press during loading does nothing.
      return SizedBox(
        height: 44,
        child: FButton(
          size: FButtonSizeVariant.sm,
          mainAxisSize: MainAxisSize.min,
          onPress: blank ? null : (loading ? () {} : onPress),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: loading ? 0 : 1,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(FLucideIcons.sparkles, size: 16),
                    Text('Ask AI'),
                  ],
                ),
              ),
              if (loading)
                SizedBox.square(
                  dimension: 16,
                  child: FCircularProgress(
                    style: FCircularProgressStyle(
                      iconStyle: IconThemeData(
                        color: AppColors.onPrimary,
                        size: 16,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Small "AI" pill that marks where the matching came from.
class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.chipBackground,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        const Icon(FLucideIcons.sparkles, size: 12, color: AppColors.primary),
        Text(
          'AI',
          style: AppText.overline.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0,
          ),
        ),
      ],
    ),
  );
}

/// The 40px round back button from the phone mockup.
class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPress});

  final VoidCallback onPress;

  @override
  Widget build(BuildContext context) => FTappable(
    semanticsLabel: 'Back',
    onPress: onPress,
    builder: (context, variants, _) => Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: variants.contains(FTappableVariant.hovered)
            ? AppColors.chipBackground
            : AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: const Icon(
        FLucideIcons.chevronLeft,
        size: 18,
        color: AppColors.textBody,
      ),
    ),
  );
}

class _Results extends ConsumerWidget {
  const _Results({required this.result, required this.wide});

  final VerseSearchResult result;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (result.verses.isEmpty) {
      return const _Message(
        icon: FLucideIcons.searchX,
        title: 'No verses found for that feeling',
        body: 'Try another word, or pick one of the feelings above.',
      );
    }
    final saved = ref.watch(savedVerseIdsProvider);
    final count = result.verses.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Semantics(
          header: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Row(
                spacing: 8,
                children: [
                  const _AiBadge(),
                  Flexible(
                    child: Text(
                      _heading(result.feelingLabel),
                      style: AppText.body.copyWith(
                        fontSize: wide ? 15 : 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 40),
                child: Text(
                  '$count ${count == 1 ? 'verse' : 'verses'} found',
                  style: AppText.overline.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
        VerseGrid(
          columns: wide ? 2 : 1,
          gap: wide ? 18 : 20,
          children: [
            for (final verse in result.verses)
              VerseCard(
                verse: verse,
                saved: saved.contains(verse.id),
                onToggleSaved: () => toggleFavorite(
                  context,
                  ref,
                  verse,
                  feelingLabel: result.feelingLabel,
                ),
                arabicSize: wide ? 24 : 22,
                padding: EdgeInsets.all(wide ? 22 : 18),
              ),
          ],
        ),
        Text(
          'Matched by AI. Verses are from the Quran.',
          textAlign: TextAlign.center,
          style: AppText.caption,
        ),
      ],
    );
  }

  /// "Verses matched to restlessness"; text that matched no particular
  /// feeling just gets "Verses for you".
  static String _heading(String label) {
    final l = label.trim().toLowerCase();
    return (l.isEmpty || l == 'general')
        ? 'Verses for you'
        : 'Verses matched to ${feelingNoun(l)}';
  }
}

/// Centered icon + title + line, for the prompt and empty states.
class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      spacing: 10,
      children: [
        Icon(icon, size: 32, color: AppColors.iconMuted),
        Text(title, textAlign: TextAlign.center, style: AppText.sectionTitle),
        Text(body, textAlign: TextAlign.center, style: AppText.body),
      ],
    ),
  );
}

class _SearchError extends StatelessWidget {
  const _SearchError({required this.reason, required this.onRetry});

  /// The API's explanation, e.g. "Couldn't reach the server…".
  final String? reason;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32),
    child: Column(
      spacing: 12,
      children: [
        const Icon(FLucideIcons.wifiOff, size: 32, color: AppColors.iconMuted),
        Text(
          "Couldn't search right now.",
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
