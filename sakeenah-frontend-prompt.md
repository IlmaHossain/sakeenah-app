# Sakeenah — Flutter Frontend Build Prompt

Paste this whole file to Claude Code inside an empty (or freshly-created) Flutter project folder as your opening instruction. "Sakeenah" is a placeholder app name — rename it anywhere you like.

## How to work through this prompt

Work through the build order in §10 **one numbered step at a time, not all at once.** After finishing a step:

1. Stop.
2. Summarize what you changed and which files it touched.
3. Tell me exactly how to verify it (a command to run, a screen to look at, a device to test on).
4. Wait for me to confirm before starting the next numbered step — don't chain straight into it even if it seems obvious.

For the very first step (project scaffolding and architecture decisions), use Claude Code's **Plan Mode** — press `Shift+Tab` to cycle into it before you give the go-ahead — so the folder structure and architecture below get reviewed before any files are written, rather than after. Once a plan's approved, switch back to normal mode (another `Shift+Tab`) so individual edits still ask for approval as you go.

## Progress — resume here (last updated 2026-10-25)

**Steps 1–7 are done and confirmed by the user. Step 8 (platform verification) is in progress and was paused by the user.** Read `docs/FILES.md` first: it documents every file, the dependency pins, the hand-edited platform config, and how to run against the local backend.

Working rules the user set (keep following them):
- After each step: stop, report what changed, list every file created/modified/deleted, give verification steps, and wait for a go-ahead.
- Every Dart file gets a `///` library doc header, and `docs/FILES.md` is updated each step.
- Use `set -o pipefail` (or grep for "✓ Built") when checking builds, so a failure isn't hidden by `| tail`.

Step 8 status:
- ✅ `flutter doctor`: no issues.
- ✅ `flutter test`: 43 tests pass. `flutter analyze`: clean.
- ✅ Builds: `flutter build web`, `flutter build apk --debug`, `flutter build ios --no-codesign`.
- ✅ Chrome: `flutter run -d chrome --web-port 8080` launches without errors. Port 8080 is required because the backend's CORS allows only localhost:3000, :5000 and :8080.
- ✅ iOS simulator (iPhone 17): runs, and the live end-to-end test passed against the real backend: `flutter test integration_test -d <simulator id>`. The simulator was already signed in.
- 🟡 Android: created an emulator `Sakeenah_Pixel_8` (Android 35, Google Play image). The app runs, and tapping "Continue with Google" opens the native account picker, so the Android OAuth/SHA-1 setup works. **Not yet done:**
  1. The user signs into a Google account on the emulator. Claude must not enter credentials.
  2. Run `flutter test integration_test -d emulator-5554` (backend at `http://10.0.2.2:8000`).
  3. Reinstall to confirm the new app label "Sakeenah" shows. The label edit is saved and builds; the reinstall was interrupted.
- After that: write the Step 8 report and finish.

Fixes made during Step 8 (already in the code and in `docs/FILES.md`):
- **Provider cycle (real bug from Step 4):** `apiClientProvider` refreshes tokens through `authRepositoryProvider`, so the auth repository must use `publicApiClientProvider` (a token-free client) for `POST /auth/google`. Otherwise Riverpod throws `CircularDependencyError` on the first real request, and the UI shows "Couldn't reach the server". Widget tests fake both providers, so they can't catch this. The integration test does.
- **iOS/desktop base URL:** defaults to `http://127.0.0.1:8000`, not `localhost`. On the simulator `localhost` can resolve to IPv6 `::1`, and the backend binds only to 127.0.0.1. Web keeps `localhost`, because CORS checks the page's origin; Android uses `10.0.2.2`.
- Debug builds print the underlying cause of each failed API call (`API GET … failed: …`).
- Removed the viewport meta from `web/index.html`, because Flutter web replaces it.
- App label "Sakeenah" in `android/app/src/main/AndroidManifest.xml` and `CFBundleName` in `ios/Runner/Info.plist`.
- Added `integration_test` (SDK) to dev_dependencies, plus `integration_test/live_backend_test.dart`. It saves and then unsaves one favorite, so the account ends up unchanged.

Open items to mention to the user (not done, they're optional):
- Web and app icons are still Flutter's default logo. Google's account picker also shows the Flutter logo; that branding comes from the Google Cloud OAuth consent screen, not the app.
- What the backend does for a duplicate `POST /favorites` is unknown; the app avoids sending duplicates.
- The first `GET /verses/default` after a fresh start was slow (about 1 minute on the iOS simulator); later calls were fast.

## 1. What we're building

An Islamic app called **Sakeenah** ("Find me a verse for my feeling"). A user signs in with Google, sees a few default verses right away, and can type or tap how they feel (e.g. "I'm feeling restless") to get Quran verses matched to that feeling. They can save any verse — default or searched — as a favorite, and favorites are grouped by the feeling they were saved under.

This is the **frontend only**. It talks to a separate FastAPI backend (see the companion backend prompt) over a REST API. Do not build backend logic here — call the API.

## 2. Hard requirement: one codebase, three platforms

This must be a single Flutter codebase that runs on **Android, iOS, and Web**. Concretely:

- Use **Firebase Authentication** (Google provider) for sign-in, not raw Google OAuth client management — it works cleanly across Android/iOS/Web and Firebase handles the underlying OAuth clients for you. Set it up with `flutterfire configure` (from the `flutterfire_cli` package) once the Firebase project exists; it generates `google-services.json` (Android), `GoogleService-Info.plist` (iOS), and `firebase_options.dart` (used by all platforms, including Web) automatically. On mobile, pair `firebase_auth` with the `google_sign_in` package to get the native account picker, then exchange its credential with `firebase_auth`. On Web, call Firebase's own `signInWithPopup`/`signInWithRedirect` with `GoogleAuthProvider` directly — the separate `google_sign_in` web plugin isn't needed there.
- Avoid `flutter_secure_storage` as the *only* token store — it has no secure backing on Web. Use it on Android/iOS, and fall back to `shared_preferences` (or `web` package's storage) on Web, behind one small `TokenStorage` abstraction so the rest of the app doesn't care which platform it's on.
- Verify all three targets actually build before calling anything "done": `flutter run -d chrome`, `flutter run -d <android-emulator-or-device>`, and at minimum `flutter build ios --no-codesign` (a full iOS run needs a Mac/Xcode, but the build should not error).
- Run `flutter doctor` first and fix anything red before writing code.

## 3. Tech stack

- Flutter (latest stable channel)
- **forui** for UI components (https://pub.dev/packages/forui) — use its real components, don't hand-roll look-alikes where forui already has the widget (buttons, text fields, chips/tags, cards if available). Read its docs for the current API before using it.
- State management: **Riverpod** (recommended — simpler to reason about than BLoC for a beginner, and good test support). Provider is an acceptable fallback if you're more comfortable with it, but pick one and stay consistent.
- Routing: **go_router** (supports deep links and works cleanly on web).
- Networking: `dio` or `http` + a small typed API client wrapper.
- `firebase_core` + `firebase_auth` for auth, plus `google_sign_in` on Android/iOS only (see §2).
- `flutterfire_cli` (dev-time only, used to run `flutterfire configure`).
- `flutter_secure_storage` + `shared_preferences` behind a `TokenStorage` abstraction (see above) — note that `firebase_auth` already keeps the user signed in across restarts on its own, so this abstraction is really just for *your own backend's* JWT, not the Firebase session itself.

## 4. Design reference

A full design mockup (mobile + web) already exists. If you can open links, it's here: https://claude.ai/artifact/CfA9TzAP91CHCDyLsStHSY — otherwise, rebuild from the spec below, which is complete enough on its own.

**Palette**
- Background: `#FBF7EF` (warm cream)
- Surface/card: `#FFFFFF`
- Primary accent: `#1E6F54` (deep emerald) — make this a theme color, not hardcoded, since it should be easy to re-skin later
- Soft accent background: `#E7F0EA`
- Gold decorative accent (sparingly): `#BE9B4E`
- Text primary: `#1F2420` / `#23281F`
- Text secondary/muted: `#6B6F68` / `#5B6158`
- Chip background (unselected): `#F1EDE2`
- Borders: `#ECE7DA` / `#DEDAD0`

**Type**
- UI text: Inter (400/500/600/700)
- Verse translation (English): Lora, italic
- Arabic verse text: Amiri (or Noto Naskh Arabic), right-to-left, generous line-height (~1.9)

**Tone**: minimal, generous whitespace, soft rounded corners (14–18px), no gradients, no emoji as icons — use real icon glyphs (Material icons or forui's icon set is fine).

## 5. Screens

### 5.1 Sign In
- Logo mark + app name ("Sakeenah") + short tagline.
- A single **"Continue with Google"** button, standard style (white background, border, Google "G" logo, dark text).
- Small terms/privacy footnote.
- **Responsive**: on narrow widths, stack vertically (branding on top, sign-in card below). On wide widths (web desktop), split into two side-by-side panels — branding/tagline on the left, the sign-in card centered on the right.

### 5.2 Home (shown immediately after sign-in)
- Greeting ("Assalamu Alaikum, {name}") + avatar.
- A prominent search field: placeholder **"How are you feeling today?"**.
- A horizontally scrollable row of **feeling chips** the user can tap instead of typing. Use exactly this v1 taxonomy so it matches the backend: **Anxious, Grateful, Hopeless, Restless, Hopeful, Lonely**. Tapping a chip should behave like submitting that word as the search text.
- "Today's Verses" section: a small list (2–3) of **default verses** returned by the backend — each card shows the Arabic text, the English translation (italic), the Surah/Ayah reference, and a heart icon to save/unsave.
- Bottom tab bar (mobile) with Home / Favorites. On wide screens, replace the bottom tab bar with a **persistent left sidebar** (logo, Home/Favorites nav items, small account row at the bottom) instead of literally scaling up the phone layout — use a `LayoutBuilder`/breakpoint (e.g. width ≥ 900px → sidebar layout, else bottom-tab layout).

### 5.3 Search Results
- Triggered by typing free text or tapping a chip.
- Shows the entered/selected feeling, the matched feeling chip highlighted, and a results list/grid of verse cards (same card style as Home), each with its own save toggle — a verse can already be saved, so reflect that saved state (filled heart) if it's in the user's favorites.
- On mobile this can take over the screen (back button, clear button on the search field). On wide screens it can stay inside the same sidebar layout as Home, just replacing the content area.

### 5.4 Favorites
- Verses the user has saved, **grouped by the feeling they were saved under** — section header per group (e.g. "RESTLESS", "GRATEFUL").
- Verses saved straight from the Home defaults (no feeling context) go in a **"GENERAL"** group.
- Each card: same style, filled heart that unsaves on tap.
- Same mobile bottom-tab / wide-screen sidebar pattern as Home, with Favorites active.

## 6. Data models (Dart)

```dart
class Verse {
  final String id;
  final String surahName;
  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final String translation;
  final List<String> feelingTags;
}

class FavoriteVerse {
  final String id;
  final Verse verse;
  final String? feelingLabel; // null/"general" = saved without a feeling search
  final DateTime savedAt;
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final String? photoUrl;
}
```

## 7. API contract (matches the backend prompt — keep in sync if either side changes)

- `POST /auth/google` — body `{ idToken }` (the **Firebase** ID token from `FirebaseAuth.instance.currentUser.getIdToken()`, not a raw Google token) → `{ accessToken, user }`
- `GET /verses/default` — auth required → `Verse[]`
- `POST /verses/search` — body `{ text }` → `{ feelingLabel, verses: Verse[] }`
- `GET /favorites` → `FavoriteVerse[]`
- `POST /favorites` — body `{ verseId, feelingLabel? }` → `FavoriteVerse`
- `DELETE /favorites/{id}`

Store the backend base URL in a build-time config (e.g. `--dart-define=API_BASE_URL=...`) so it's easy to point at localhost during development and a real host later, and so Web, Android, and iOS can each use a different host if needed (e.g. `10.0.2.2` for the Android emulator vs `localhost` for web).

## 8. Architecture — use standard, conventional Flutter patterns

Don't invent a custom architecture. Use the widely-taught combination of **feature-first folders** + **Riverpod** for state + a **Repository pattern** for data access, so the codebase looks like idiomatic Flutter to anyone who opens it later:

- **Presentation layer** (per feature): screens/widgets. No business logic, no direct API calls — only reads state from providers and calls notifier methods.
- **Application/state layer** (per feature): Riverpod `Notifier`/`AsyncNotifier` classes holding UI state (loading/data/error) for that feature, calling into the repository layer below.
- **Data layer**: one Repository class per domain concept (`AuthRepository`, `VerseRepository`, `FavoritesRepository`) — these are the *only* classes that know about the `ApiClient`/HTTP calls. Nothing above them touches `dio`/`http` directly.
- **Core**: cross-cutting stuff that isn't feature-specific — the API client itself, theme, router, `TokenStorage`.

```
lib/
  core/
    network/        (ApiClient, interceptors, TokenStorage)
    theme/           (colors, text styles, forui theme setup)
    router/
  data/
    repositories/    (AuthRepository, VerseRepository, FavoritesRepository)
    models/          (Verse, FavoriteVerse, AppUser — see §6)
  features/
    auth/
      presentation/  (screens/widgets)
      application/   (Riverpod providers/notifiers)
    home/
      presentation/
      application/
    search/
      presentation/
      application/
    favorites/
      presentation/
      application/
  shared/
    widgets/         (VerseCard, FeelingChip, etc. — reused across screens)
```

A screen never calls a repository directly — it goes through its feature's Riverpod provider, which calls the repository. This keeps each layer swappable and testable in isolation (e.g. you can test a notifier with a fake repository, no network needed).

## 9. Platform setup checklist (do this early, not last)

- **Firebase project**: create it at the Firebase Console, then enable the **Google** sign-in provider under Authentication → Sign-in method.
- **All platforms**: run `flutterfire configure`, selecting Android, iOS, and Web when prompted — this registers each platform's app in Firebase and writes the config files below for you.
- **Android**: confirms the package name, writes `google-services.json`. Still register your debug *and* release SHA-1/SHA-256 fingerprints in Firebase Console → Project Settings → your Android app, or Google Sign-In will fail with a configuration error on those builds.
- **iOS**: confirms the bundle ID, writes `GoogleService-Info.plist`. One manual step `flutterfire configure` doesn't do for you: open that plist, copy the `REVERSED_CLIENT_ID` value, and add it as a URL scheme in `ios/Runner/Info.plist` under `CFBundleURLTypes` — without this, the sign-in redirect back into the app won't work.
- **Web**: writes the web entry into `firebase_options.dart`. In Firebase Console → Authentication → Settings → Authorized domains, confirm `localhost` is listed (it is by default) and add any other domain you'll serve the web build from later. Also make sure the backend's CORS config (see backend prompt) allows the exact origin you're serving the Flutter web build from during development (e.g. `http://localhost:PORT`).

## 10. Build order (do it in this order, verify each step before moving on)

1. Scaffold the project, theme (colors/fonts from §4), routing skeleton, and the responsive breakpoint helper.
2. Firebase project connected (`flutterfire configure` already run, per §9) + sign-in screen + Firebase Google auth wiring + token storage + redirect to Home on success.
3. Home screen with **mocked/hardcoded** default verses first (no backend yet) to get the UI right.
4. Wire Home's default verses to the real `GET /verses/default` endpoint.
5. Search screen: text input + chips + wire to `POST /verses/search`; add loading/empty/error states.
6. Favorites: `GET/POST/DELETE /favorites`, grouping logic, save/unsave from any screen reflecting into Favorites in real time.
7. Responsive pass: confirm the sidebar layout kicks in correctly on wide windows and the web build looks right, not just scaled-up mobile.
8. Platform verification pass per §2.

## 11. Non-functional notes

- Every icon-only button needs a semantic/accessibility label.
- Handle loading, empty ("no verses found for that feeling — try another word"), and error states on the search screen explicitly — don't leave a blank screen.
- Arabic text must render right-to-left; don't force LTR on those widgets.
- Keep the accent color and other tokens in the theme, not scattered as hardcoded hex strings, so the whole app can be re-skinned later.

If anything above is ambiguous once you're in the code, make a reasonable choice, note the assumption in a comment or commit message, and keep going rather than stopping to ask.
