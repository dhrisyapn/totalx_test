import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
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

    if (success) {
      context.go(AppRoutes.home);
      return;
    }

    SnackbarService.showError(
      _authNotifier.state.errorMessage ?? 'Google sign-in failed.',
    );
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
