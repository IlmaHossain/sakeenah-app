/// App entry point.
///
/// Layer: app root. Wraps the app in Riverpod's [ProviderScope] so every
/// provider (router, repositories, notifiers) is available below it.
/// Firebase is initialized first (with the per-platform options generated
/// by `flutterfire configure`) because auth state is needed for the very
/// first route decision.
library;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: SakeenahApp()));
}
