/// End-to-end check on a real device/simulator against the real backend.
///
/// Not part of `flutter test`: run it with
/// `flutter test integration_test -d <device>` while the backend is up and
/// the device is **already signed in** (Google sign-in can't be automated).
/// It walks Steps 4–6 for real: Home loads `GET /verses/default` (which
/// also exchanges the Firebase token at `POST /auth/google`), a chip runs
/// `POST /verses/search`, and a verse is saved (`POST /favorites`), shown
/// on Favorites (`GET /favorites`) and unsaved again (`DELETE`), so the
/// account's favorites end up unchanged.
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sakeenah/main.dart' as app;
import 'package:sakeenah/shared/widgets/verse_card.dart';

/// Pumps until [finder] matches or [timeout] passes (network calls).
Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 120),
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for $finder');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('live: home, search, save and unsave a favorite', (tester) async {
    await app.main();
    await pumpUntil(tester, find.text("Today's Verses"));
    await pumpUntil(tester, find.byType(VerseCard));
    expect(find.text("Couldn't load today's verses."), findsNothing);

    // Search via a chip.
    await tester.tap(find.text('Restless'));
    await pumpUntil(tester, find.textContaining('found'));
    expect(find.text("Couldn't search right now."), findsNothing);
    await tester.tap(find.bySemanticsLabel('Back'));
    await pumpUntil(tester, find.byType(VerseCard));

    // Save the first unsaved verse on Home...
    final save = find.bySemanticsLabel('Save verse');
    await pumpUntil(tester, save);
    final card = find.ancestor(
      of: save.first,
      matching: find.byType(VerseCard),
    );
    final reference = tester.widget<VerseCard>(card).verse.reference;
    await tester.tap(save.first);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text("Couldn't update favorites"), findsNothing);

    // ...see it on Favorites...
    await tester.tap(find.text('Favorites').last);
    await pumpUntil(tester, find.text(reference));

    // ...and unsave it there, leaving the account as it was.
    final savedCard = find.ancestor(
      of: find.text(reference),
      matching: find.byType(VerseCard),
    );
    await tester.tap(
      find.descendant(
        of: savedCard,
        matching: find.bySemanticsLabel('Remove from saved'),
      ),
    );
    await tester.pump(const Duration(seconds: 3));
    expect(find.text("Couldn't update favorites"), findsNothing);
    expect(find.text(reference), findsNothing);
  });
}
