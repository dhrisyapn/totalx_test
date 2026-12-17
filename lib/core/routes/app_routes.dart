import 'package:go_router/go_router.dart';
import 'package:totalx_test/features/auth/presentation/pages/get_started.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String getStarted = '/';
  static const String home = '/home';

  static final GoRouter router = createRouter();

  /// Builds the app router with auth-session-aware initial route and redirects.
  static GoRouter createRouter({
    AuthSessionNotifier? sessionNotifier,
    GetStartedPage Function()? getStartedBuilder,
  }) {
    final session = sessionNotifier ?? AuthSessionNotifier.create();

    return GoRouter(
      initialLocation: session.isAuthenticated ? home : getStarted,
      refreshListenable: session,
      redirect: (context, state) {
        final isAuthenticated = session.isAuthenticated;
        final isOnGetStarted = state.matchedLocation == getStarted;

        if (isAuthenticated && isOnGetStarted) {
          return home;
        }
        if (!isAuthenticated && !isOnGetStarted) {
          return getStarted;
        }
        return null;
      },
      routes: [
        GoRoute(
          path: getStarted,
          builder: (context, state) =>
              getStartedBuilder?.call() ?? const GetStartedPage(),
        ),
        GoRoute(
          path: home,
          builder: (context, state) => const HomePage(),
        ),
      ],
    );
  }
}
