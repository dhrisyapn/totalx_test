import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

class TermsAndPrivacyText extends StatelessWidget {
  const TermsAndPrivacyText({super.key});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: AppTheme.mutedOpacity,
      child: Text.rich(
        TextSpan(
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            const TextSpan(text: 'By Continuing, I agree to TotalX’s '),
            TextSpan(
              text: 'Terms and condition',
              style: AppTheme.termsLinkStyle,
            ),
            const TextSpan(text: ' &\n'),
            TextSpan(
              text: 'privacy policy',
              style: AppTheme.termsLinkStyle,
            ),
          ],
        ),
      ),
    );
  }
}
