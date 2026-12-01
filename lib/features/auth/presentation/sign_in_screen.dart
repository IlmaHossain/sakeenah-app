/// Sign-in screen: branding plus a single "Continue with Google" button.
///
/// Layer: features/auth/presentation. Reads [authControllerProvider] for
/// the loading/error state and calls `signInWithGoogle()`. It never
/// navigates itself: the router redirects to Home when the auth state
/// changes.
///
/// Layout (mockup artboards "Sign In" and "Sign In — Web"):
/// * **narrow**: a 372px branding panel on top, then a white rounded sheet
///   that overlaps it by 28px and holds the welcome text, button and terms.
///   On phones the button sits at the bottom of the sheet (thumb reach);
///   from 600px (tablets) the sheet's content is a centered 440px block
///   instead, so there's no big gap between the text and the button.
/// * **wide** (≥ 900px): two equal panels side by side, branding on the
///   left and the sign-in card (max 400px) centered on the right.
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/google_logo.dart';
import '../../../shared/widgets/logo_mark.dart';
import '../application/auth_controller.dart';

const _tagline = 'A verse for how you feel';
const _welcomeBody =
    'Sign in to receive verses chosen for how you feel, and save the ones '
    'that bring you peace.';

class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.background,
    child: ResponsiveBuilder(
      narrow: (_) => const _NarrowLayout(),
      wide: (_) => const _WideLayout(),
    ),
  );
}

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      child: ConstrainedBox(
        // Fill the screen on tall phones, scroll on short ones.
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // The 372px panel takes only 344px of layout; its last 28px
              // sit under the sheet, which is painted after it.
              const SizedBox(
                height: 344,
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  maxHeight: 372,
                  child: _Branding(compact: true),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(28, 36, 28, 28),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x0D1F2420),
                        blurRadius: 24,
                        offset: Offset(0, -10),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: constraints.maxWidth < Breakpoints.tablet
                        ? const Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _WelcomeText(titleSize: 24, bodySize: 14),
                              SizedBox(height: 32),
                              Spacer(),
                              _SignInActions(buttonHeight: 52),
                            ],
                          )
                        : Align(
                            alignment: const Alignment(0, -0.4),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 440),
                              child: const Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _WelcomeText(titleSize: 26, bodySize: 15),
                                  SizedBox(height: 32),
                                  _SignInActions(buttonHeight: 52),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _WideLayout extends StatelessWidget {
  const _WideLayout();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Expanded(child: _Branding(compact: false)),
      Expanded(
        child: ColoredBox(
          color: AppColors.surface,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(60),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _WelcomeText(titleSize: 28, bodySize: 15),
                    SizedBox(height: 32),
                    _SignInActions(buttonHeight: 56),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// The soft-green panel: decorative octagram, logo, wordmark, tagline.
class _Branding extends StatelessWidget {
  const _Branding({required this.compact});

  /// Phone sizes when true, desktop sizes when false.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final square = compact ? 180.0 : 260.0;
    final circle = compact ? 76.0 : 96.0;
    return ColoredBox(
      color: AppColors.heroPanel,
      child: ClipRect(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Two overlapping rounded squares form a faint eight-point star,
            // a classic Islamic geometric motif.
            for (final angle in const [0.0, 0.785398])
              Transform.rotate(
                angle: angle,
                child: Container(
                  width: square,
                  height: square,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(compact ? 18 : 24),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: circle,
                    height: circle,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x1A1F2420),
                          blurRadius: 18,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: LogoMark(size: circle / 2, showStar: true),
                  ),
                  SizedBox(height: compact ? 18 : 22),
                  Semantics(
                    header: true,
                    child: Text(
                      'Sakeenah',
                      style: AppText.wordmark(compact ? 32 : 44),
                    ),
                  ),
                  SizedBox(height: compact ? 6 : 8),
                  Text(
                    _tagline,
                    style: AppText.caption.copyWith(
                      fontSize: compact ? 14 : 16,
                      color: AppColors.textSecondaryStrong,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 24),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 360),
                      child: Text(
                        '"Verses chosen for how you feel — search in your own '
                        'words or pick a feeling, and keep the ones that '
                        'bring you peace."',
                        textAlign: TextAlign.center,
                        style: AppText.translation.copyWith(height: 1.6),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeText extends StatelessWidget {
  const _WelcomeText({required this.titleSize, required this.bodySize});

  final double titleSize;
  final double bodySize;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Welcome', style: AppText.title.copyWith(fontSize: titleSize)),
      const SizedBox(height: 8),
      Text(_welcomeBody, style: AppText.body.copyWith(fontSize: bodySize)),
    ],
  );
}

/// Google button, inline error message, and the terms footnote.
class _SignInActions extends ConsumerWidget {
  const _SignInActions({required this.buttonHeight});

  final double buttonHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final loading = auth.isLoading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: buttonHeight,
          child: FButton(
            variant: FButtonVariant.outline,
            onPress: loading
                ? null
                : () => ref
                      .read(authControllerProvider.notifier)
                      .signInWithGoogle(),
            prefix: loading ? const FCircularProgress() : const GoogleLogo(),
            child: Text(
              loading ? 'Signing in…' : 'Continue with Google',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        if (auth.hasError) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              "Couldn't sign you in. Please check your connection and try again.",
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
        const SizedBox(height: 18),
        // Terms/Privacy are styled as links; they get real URLs once the
        // pages exist.
        Text.rich(
          TextSpan(
            text: 'By continuing, you agree to our ',
            children: [
              TextSpan(
                text: 'Terms',
                style: TextStyle(color: AppColors.primary),
              ),
              TextSpan(text: ' and '),
              TextSpan(
                text: 'Privacy Policy',
                style: TextStyle(color: AppColors.primary),
              ),
              TextSpan(text: '.'),
            ],
          ),
          textAlign: TextAlign.center,
          style: AppText.caption.copyWith(
            fontSize: 12,
            height: 1.6,
            color: AppColors.textPlaceholder,
          ),
        ),
      ],
    );
  }
}
