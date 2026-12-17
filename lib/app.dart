import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';
import 'package:totalx_test/core/routes/app_routes.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.router});

  final GoRouter? router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Totalx Test',
      theme: AppTheme.lightTheme,
      scaffoldMessengerKey: scaffoldMessengerKey,
      routerConfig: router ?? AppRoutes.router,
    );
  }
}
