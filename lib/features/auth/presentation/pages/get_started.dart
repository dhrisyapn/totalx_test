import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/assets/app_assets.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:totalx_test/features/auth/presentation/widgets/terms_and_privacy_text.dart';

class GetStartedPage extends StatelessWidget {
  const GetStartedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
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
                    Text.rich(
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
                    ),
                    const Spacer(flex: 1),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        child: Image.asset(
                          AppAssets.getStartedHero,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    const Spacer(flex: 2),
                    const GoogleSignInButton(),
                    const SizedBox(height: 16),
                    const TermsAndPrivacyText(),
                    const Spacer(flex: 3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
