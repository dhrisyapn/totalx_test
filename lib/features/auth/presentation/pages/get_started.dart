import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/services/snackbar_service.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_provider.dart';
import 'package:totalx_test/features/auth/presentation/widgets/get_started_body.dart';

class GetStartedPage extends StatefulWidget {
  const GetStartedPage({super.key, this.authNotifier});

  final AuthNotifier? authNotifier;

  @override
  State<GetStartedPage> createState() => _GetStartedPageState();
}

class _GetStartedPageState extends State<GetStartedPage> {
  late final AuthNotifier _authNotifier;
  late final bool _ownsNotifier;

  @override
  void initState() {
    super.initState();
    _ownsNotifier = widget.authNotifier == null;
    _authNotifier = widget.authNotifier ?? AuthNotifier.create();
  }

  @override
  void dispose() {
    if (_ownsNotifier) {
      _authNotifier.dispose();
    }
    super.dispose();
  }

  Future<void> _handleGoogleSignIn() async {
    final success = await _authNotifier.signInWithGoogle();
    if (!mounted) return;

    // Navigation after a sign-in is owned by the router's redirect, which is
    // driven by the auth session notifier. Navigating here as well would race
    // with that redirect.
    if (!success) {
      SnackbarService.showError(
        _authNotifier.state.errorMessage ?? 'Google sign-in failed.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: _authNotifier,
        builder: (context, _) {
          return GetStartedBody(
            isLoading: _authNotifier.state.isLoading,
            onGoogleSignInTap: _handleGoogleSignIn,
          );
        },
      ),
    );
  }
}
