/// The one function every heart button calls.
///
/// Layer: features/favorites/presentation. Wraps
/// `FavoritesController.toggle` and turns a failure into a forui toast
/// ("Couldn't update favorites" plus the reason), so Home, Search and
/// Favorites behave the same. The heart has already flipped back by the
/// time the toast shows.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/network/api_client.dart';
import '../../../data/models/verse.dart';
import '../application/favorites_controller.dart';

Future<void> toggleFavorite(
  BuildContext context,
  WidgetRef ref,
  Verse verse, {
  String? feelingLabel,
}) async {
  try {
    await ref
        .read(favoritesProvider.notifier)
        .toggle(verse, feelingLabel: feelingLabel);
  } on ApiException catch (e) {
    if (!context.mounted) return;
    showFToast(
      context: context,
      variant: FToastVariant.destructive,
      icon: const Icon(FLucideIcons.circleAlert),
      title: const Text("Couldn't update favorites"),
      description: Text(e.message),
    );
  }
}
