import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:totalx_test/features/auth/presentation/widgets/terms_and_privacy_text.dart';

/// Main scrollable layout for the onboarding and Google sign-in screen.
class GetStartedBody extends StatelessWidget {
  const GetStartedBody({
    super.key,
    required this.isLoading,
    required this.onGoogleSignInTap,
  });

  final bool isLoading;
  final VoidCallback onGoogleSignInTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.screenHorizontalPadding,
        ),
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(flex: 2),
                  Text(
                    'Login or create an Account',
                    style: textTheme.titleLarge,
                  ),
                  const Spacer(flex: 3),
                  const _WelcomeBrandTitle(),
                  const Spacer(flex: 1),
                  const _GetStartedHeroImage(),
                  const Spacer(flex: 2),
                  GoogleSignInButton(
                    isLoading: isLoading,
                    onTap: onGoogleSignInTap,
                  ),
                  const SizedBox(height: 16),
                  const TermsAndPrivacyText(),
                  const Spacer(flex: 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeBrandTitle extends StatelessWidget {
  const _WelcomeBrandTitle();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Welcome\n',
            style: textTheme.headlineMedium,
          ),
          TextSpan(
            text: 'TOTAL-X',
            style: textTheme.headlineLarge,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _GetStartedHeroImage extends StatelessWidget {
  const _GetStartedHeroImage();

  @override
  Widget build(BuildContext context) {
    final availableWidth = MediaQuery.sizeOf(context).width -
        (AppTheme.screenHorizontalPadding * 2) -
        30;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Image.asset(
          AppAssets.getStartedHero,
          fit: BoxFit.contain,
          // Decode close to the size the image is drawn at instead of at the
          // full source resolution.
          cacheWidth: availableWidth.round().clamp(1, 2048),
        ),
      ),
    );
  }
}
