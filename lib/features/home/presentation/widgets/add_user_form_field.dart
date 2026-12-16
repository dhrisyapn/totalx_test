import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Labeled rounded text input used in the add-user modal.
class AddUserFormField extends StatelessWidget {
  const AddUserFormField({
    super.key,
    required this.label,
    required this.hintText,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
  });

  final String label;
  final String hintText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;

  OutlineInputBorder _buildBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.addUserFieldRadius),
      borderSide: BorderSide(color: color, width: 1),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 9),
          child: Text(label, style: AppTheme.addUserLabelStyle),
        ),
        const SizedBox(height: 4),
        TextField(
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          inputFormatters: inputFormatters,
          style: AppTheme.addUserInputStyle,
          decoration: InputDecoration(
            isDense: true,
            hintText: hintText,
            hintStyle: AppTheme.addUserHintStyle,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10.5,
            ),
            border: _buildBorder(AppTheme.addUserFieldBorder),
            enabledBorder: _buildBorder(AppTheme.addUserFieldBorder),
            focusedBorder: _buildBorder(AppTheme.addUserSaveButtonBg),
          ),
        ),
      ],
    );
  }
}
