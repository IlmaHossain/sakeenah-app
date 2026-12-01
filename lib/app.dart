/// Root widget: wires the router and the forui theme together.
///
/// Layer: app root. Material comes from the standalone `material_ui` package
/// (decoupled from the framework in Flutter 3.47; forui builds on it).
/// `MaterialApp.router` provides navigation, localization
/// and a Material fallback theme; its `builder` wraps every route in
/// `FTheme` so all forui widgets pick up [AppTheme.forui]. `FToaster` is
/// mounted here once so any screen can show a toast later.
///
/// [_DragScrollBehavior] also lets a mouse click-and-drag scroll lists
/// (Flutter only allows touch dragging by default), which matters for the
/// sideways chip row in a narrow Chrome window.
library;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

class SakeenahApp extends ConsumerWidget {
  const SakeenahApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Sakeenah',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      localizationsDelegates: FLocalizations.localizationsDelegates,
      supportedLocales: FLocalizations.supportedLocales,
      theme: AppTheme.material,
      scrollBehavior: const _DragScrollBehavior(),
      builder: (context, child) => FTheme(
        data: AppTheme.forui,
        child: FToaster(child: child!),
      ),
    );
  }
}

/// Default scrolling plus mouse (and trackpad/stylus) drag on every
/// scrollable, so web and desktop users can drag lists like on a phone.
class _DragScrollBehavior extends MaterialScrollBehavior {
  const _DragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    ...super.dragDevices,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
