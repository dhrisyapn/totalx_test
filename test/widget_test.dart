import 'package:flutter_test/flutter_test.dart';
import 'package:totalx_test/app.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:totalx_test/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/watch_auth_state_usecase.dart';
import 'package:totalx_test/features/auth/presentation/pages/get_started.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_provider.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';

class _FakeAuthRepository implements AuthRepositoryInterface {
  @override
  Stream<AuthUser?> authStateChanges() => const Stream.empty();

  @override
  AuthUser? getCurrentUser() => null;

  @override
  Future<AuthUser> signInWithGoogle() {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('MyApp renders GetStartedPage when signed out', (tester) async {
    final repo = _FakeAuthRepository();
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repo),
      watchAuthStateUseCase: WatchAuthStateUseCase(repo),
      signOutUseCase: SignOutUseCase(repo),
    );
    addTearDown(session.dispose);

    final authNotifier = AuthNotifier(SignInWithGoogleUseCase(repo));
    addTearDown(authNotifier.dispose);

    final router = AppRoutes.createRouter(
      sessionNotifier: session,
      getStartedBuilder: (context) => GetStartedPage(authNotifier: authNotifier),
    );

    await tester.pumpWidget(MyApp(router: router));
    await tester.pumpAndSettle();

    expect(find.byType(GetStartedPage), findsOneWidget);
    expect(find.text('Login or create an Account'), findsOneWidget);
    expect(find.text('Continue With Google'), findsOneWidget);
  });
}
