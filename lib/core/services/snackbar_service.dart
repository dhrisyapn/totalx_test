import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/widgets/app_snackbar.dart';

/// Service facade for displaying standardized feedback snackbars.
class SnackbarService {
  SnackbarService._();

  static const Duration _defaultDuration = Duration(seconds: 3);

  /// Displays an error snackbar with [message].
  static void showError(
    String message, {
    Duration duration = _defaultDuration,
  }) {
    AppSnackBar.show(message, backgroundColor: Colors.red, duration: duration);
  }

  /// Displays a success snackbar with [message].
  static void showSuccess(
    String message, {
    Duration duration = _defaultDuration,
  }) {
    AppSnackBar.show(
      message,
      backgroundColor: Colors.green,
      duration: duration,
    );
  }

  /// Displays a neutral/informational snackbar with [message].
  static void show(
    String message, {
    Color background = Colors.black,
    Duration duration = _defaultDuration,
  }) {
    AppSnackBar.show(message, backgroundColor: background, duration: duration);
  }
}
