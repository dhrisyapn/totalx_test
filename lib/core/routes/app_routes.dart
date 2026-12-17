import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:totalx_test/features/auth/presentation/pages/get_started.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String getStarted = '/';
  static const String home = '/home';

  /// Builds the app router with an auth-session-aware initial route and redirects.
  ///
  /// The session notifier is the single source of truth for authentication:
  /// it is registered as the router's [GoRouter.refreshListenable], so a
  /// sign-in or a sign-out moves the user between routes on its own. No
  /// screen should navigate explicitly after changing the session.
  static GoRouter createRouter({
    required AuthSessionNotifier sessionNotifier,
    WidgetBuilder? getStartedBuilder,
    WidgetBuilder? homeBuilder,
  }) {
    return GoRouter(
      initialLocation: sessionNotifier.isAuthenticated ? home : getStarted,
      refreshListenable: sessionNotifier,
      redirect: (context, state) {
        final isAuthenticated = sessionNotifier.isAuthenticated;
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
              getStartedBuilder?.call(context) ?? const GetStartedPage(),
        ),
        GoRoute(
          path: home,
          builder: (context, state) =>
              homeBuilder?.call(context) ??
              HomePage(sessionNotifier: sessionNotifier),
        ),
      ],
    );
  }
}
