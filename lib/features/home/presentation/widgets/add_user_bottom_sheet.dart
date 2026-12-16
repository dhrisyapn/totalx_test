import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_action_button.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_avatar_picker.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_form_field.dart';

/// Modal bottom sheet styled as a floating dialog card anchored near the bottom.
class AddUserBottomSheet extends StatelessWidget {
  const AddUserBottomSheet({super.key});

  /// Shows the add-user bottom sheet UI.
  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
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
                  child: const AddUserBottomSheet(),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.homeCardBackground,
      borderRadius: BorderRadius.circular(AppTheme.addUserSheetRadius),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 22, 12, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Add A New User',
              style: AppTheme.addUserTitleStyle,
            ),
            const SizedBox(height: 14),
            Center(
              child: AddUserAvatarPicker(onTap: () {}),
            ),
            const SizedBox(height: 16),
            const AddUserFormField(
              label: 'Name',
              hintText: 'Sam Curren',
              keyboardType: TextInputType.name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            AddUserFormField(
              label: 'Age',
              hintText: '43',
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: 12),
            const AddUserFormField(
              label: 'Contact Number',
              hintText: '91 9876543210',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AddUserActionButton(
                  label: 'Cancel',
                  backgroundColor: AppTheme.addUserCancelButtonBg,
                  textStyle: AppTheme.addUserCancelButtonStyle,
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 8),
                AddUserActionButton(
                  label: 'Save',
                  backgroundColor: AppTheme.addUserSaveButtonBg,
                  textStyle: AppTheme.addUserSaveButtonStyle,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
