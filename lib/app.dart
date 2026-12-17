import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';
import 'package:totalx_test/features/auth/presentation/provider/auth_session_provider.dart';

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.router, this.sessionNotifier});

  /// Router override, used by tests to inject a pre-built router.
  final GoRouter? router;

  /// Session notifier override, used by tests to inject a fake session.
  final AuthSessionNotifier? sessionNotifier;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  AuthSessionNotifier? _sessionNotifier;
  late final bool _ownsSessionNotifier;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _ownsSessionNotifier = widget.sessionNotifier == null;

    if (widget.router != null) {
      _router = widget.router!;
      _sessionNotifier = widget.sessionNotifier;
      return;
    }

    final session = widget.sessionNotifier ?? AuthSessionNotifier.create();
    _sessionNotifier = session;
    _router = AppRoutes.createRouter(sessionNotifier: session);
  }

  @override
  void dispose() {
    if (_ownsSessionNotifier) {
      _sessionNotifier?.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Total-X',
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: _router,
    );
  }
}
