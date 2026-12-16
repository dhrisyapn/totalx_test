import 'package:material_ui/material_ui.dart';

/// Global key used by [AppSnackBar] to show snackbars without a [BuildContext].
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Utility for displaying styled [SnackBar] notifications via [scaffoldMessengerKey].
class AppSnackBar {
  AppSnackBar._();

  static void show(
    String message, {
    Color backgroundColor = Colors.red,
    Duration duration = const Duration(seconds: 3),
    SnackBarBehavior behavior = SnackBarBehavior.floating,
    EdgeInsetsGeometry? margin,
    TextStyle? textStyle,
  }) {
    final snack = SnackBar(
      content: Text(
        message,
        textAlign: TextAlign.center,
        style: textStyle ?? const TextStyle(color: Colors.white, fontSize: 14),
      ),
      backgroundColor: backgroundColor,
      duration: duration,
      elevation: 1,
      margin:
          margin ??
          (behavior == SnackBarBehavior.floating
              ? const EdgeInsets.all(16.0)
              : null),
      behavior: behavior,
      dismissDirection: DismissDirection.horizontal,
    );

    scaffoldMessengerKey.currentState
      ?..clearSnackBars()
      ..showSnackBar(snack);
  }
}
