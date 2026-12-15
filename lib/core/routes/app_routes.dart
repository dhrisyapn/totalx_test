import 'package:go_router/go_router.dart';
import 'package:totalx_test/features/auth/presentation/pages/get_started.dart';
import 'package:totalx_test/features/home/presentation/pages/home_page.dart';

class AppRoutes {
  AppRoutes._();

  static const String getStarted = '/';
  static const String home = '/home';

  static final GoRouter router = GoRouter(
    initialLocation: getStarted,
    routes: [
      GoRoute(
        path: getStarted,
        builder: (context, state) => const GetStartedPage(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => const HomePage(),
      ),
    ],
  );
}
