import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Displays a floating, keyboard-aware modal bottom sheet matching the app card width.
Future<T?> showFloatingBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
            child: Align(
              alignment: Alignment.bottomCenter,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.addUserMaxWidth,
                ),
                child: builder(sheetContext),
              ),
            ),
          ),
        ),
      );
    },
  );
}
