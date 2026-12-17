import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_exception.dart';
import 'package:totalx_test/features/auth/domain/entities/auth_user.dart';
import 'package:totalx_test/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:totalx_test/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:totalx_test/features/auth/domain/usecases/watch_auth_state_usecase.dart';
import 'package:totalx_test/features/auth/presentation/pages/get_started.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_provider.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';
import 'package:totalx_test/features/auth/presentation/states/auth_state.dart';
import 'package:totalx_test/features/auth/presentation/widgets/google_sign_in_button.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';

class _FakeAuthRepository implements AuthRepositoryInterface {
  _FakeAuthRepository(
    this._onSignIn, {
    this._currentUser,
    Stream<AuthUser?>? authStream,
  }) : _authStream = authStream ?? const Stream.empty();

  final Future<AuthUser> Function() _onSignIn;
  final AuthUser? _currentUser;
  final Stream<AuthUser?> _authStream;

  int signOutCount = 0;

  @override
  Future<AuthUser> signInWithGoogle() => _onSignIn();

  @override
  AuthUser? getCurrentUser() => _currentUser;

  @override
  Stream<AuthUser?> authStateChanges() => _authStream;

  @override
  Future<void> signOut() async {
    signOutCount++;
  }
}

Widget _buildRouterApp(AuthNotifier notifier, AuthSessionNotifier session) {
  final router = AppRoutes.createRouter(
    sessionNotifier: session,
    getStartedBuilder: (context) => GetStartedPage(authNotifier: notifier),
  );

  return MaterialApp.router(
    theme: AppTheme.lightTheme,
    scaffoldMessengerKey: scaffoldMessengerKey,
    routerConfig: router,
  );
}

void main() {
  test('AuthNotifier emits loading then authenticated on success', () async {
    final completer = Completer<AuthUser>();
    final notifier = AuthNotifier(
      SignInWithGoogleUseCase(_FakeAuthRepository(() => completer.future)),
    );
    addTearDown(notifier.dispose);

    final statuses = <AuthStatus>[];
    notifier.addListener(() => statuses.add(notifier.state.status));

    final future = notifier.signInWithGoogle();
    expect(statuses, [AuthStatus.loading]);

    completer.complete(const AuthUser(uid: 'user-1', email: 'test@example.com'));
    final result = await future;

    expect(result, isTrue);
    expect(statuses, [AuthStatus.loading, AuthStatus.authenticated]);
    expect(notifier.state.user?.uid, 'user-1');
  });

  test('AuthNotifier emits error with message on AuthException', () async {
    final notifier = AuthNotifier(
      SignInWithGoogleUseCase(
        _FakeAuthRepository(
          () async => throw const AuthException('Google sign-in was cancelled.'),
        ),
      ),
    );
    addTearDown(notifier.dispose);

    final result = await notifier.signInWithGoogle();

    expect(result, isFalse);
    expect(notifier.state.status, AuthStatus.error);
    expect(notifier.state.errorMessage, 'Google sign-in was cancelled.');
  });

  testWidgets('GoogleSignInButton shows loader and blocks taps when loading', (
    tester,
  ) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: GoogleSignInButton(
            isLoading: true,
            onTap: () => tapped = true,
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Continue With Google'), findsNothing);

    await tester.tap(find.byType(GoogleSignInButton));
    expect(tapped, isFalse);
  });

  testWidgets('GetStartedPage shows loader then navigates to HomePage on success', (
    tester,
  ) async {
    final completer = Completer<AuthUser>();
    final authController = StreamController<AuthUser?>.broadcast();
    addTearDown(authController.close);

    final repo = _FakeAuthRepository(
      () => completer.future,
      authStream: authController.stream,
    );
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repo),
      watchAuthStateUseCase: WatchAuthStateUseCase(repo),
      signOutUseCase: SignOutUseCase(repo),
    );
    addTearDown(session.dispose);

    final notifier = AuthNotifier(SignInWithGoogleUseCase(repo));
    addTearDown(notifier.dispose);

    await tester.pumpWidget(_buildRouterApp(notifier, session));
    await tester.pumpAndSettle();

    final googleButton = find.byType(GoogleSignInButton);
    await tester.ensureVisible(googleButton);
    await tester.pumpAndSettle();
    await tester.tap(googleButton);
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const AuthUser(uid: 'user-1'));
    authController.add(const AuthUser(uid: 'user-1'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('GetStartedPage shows snackbar on sign-in error', (tester) async {
    final repo = _FakeAuthRepository(
      () async => throw const AuthException('Network error.'),
    );
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repo),
      watchAuthStateUseCase: WatchAuthStateUseCase(repo),
      signOutUseCase: SignOutUseCase(repo),
    );
    addTearDown(session.dispose);

    final notifier = AuthNotifier(SignInWithGoogleUseCase(repo));
    addTearDown(notifier.dispose);

    await tester.pumpWidget(_buildRouterApp(notifier, session));
    await tester.pumpAndSettle();

    final googleButton = find.byType(GoogleSignInButton);
    await tester.ensureVisible(googleButton);
    await tester.pumpAndSettle();
    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsNothing);
    expect(find.text('Network error.'), findsOneWidget);
  });

  testWidgets('AppRoutes opens HomePage when user is already authenticated', (
    tester,
  ) async {
    final controller = StreamController<AuthUser?>.broadcast();
    addTearDown(controller.close);

    final repo = _FakeAuthRepository(
      () async => const AuthUser(uid: 'user-1'),
      currentUser: const AuthUser(uid: 'user-1'),
      authStream: controller.stream,
    );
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

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.lightTheme,
        scaffoldMessengerKey: scaffoldMessengerKey,
        routerConfig: router,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.byType(GetStartedPage), findsNothing);

    controller.add(null);
    await tester.pumpAndSettle();

    expect(find.byType(GetStartedPage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  test('AuthSessionNotifier.signOut ends the session and clears the user', () async {
    final controller = StreamController<AuthUser?>.broadcast();
    addTearDown(controller.close);

    final repo = _FakeAuthRepository(
      () async => const AuthUser(uid: 'user-1'),
      currentUser: const AuthUser(uid: 'user-1'),
      authStream: controller.stream,
    );
    final session = AuthSessionNotifier(
      getCurrentUserUseCase: GetCurrentUserUseCase(repo),
      watchAuthStateUseCase: WatchAuthStateUseCase(repo),
      signOutUseCase: SignOutUseCase(repo),
    );
    addTearDown(session.dispose);

    expect(session.isAuthenticated, isTrue);

    await session.signOut();

    expect(repo.signOutCount, 1);
    expect(session.isAuthenticated, isFalse);
    expect(session.currentUser, isNull);
  });
}
