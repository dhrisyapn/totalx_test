import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/services/pending_image_service.dart';
import 'package:totalx_test/core/services/snackbar_service.dart';
import 'package:totalx_test/core/theme/app_theme.dart';
import 'package:totalx_test/core/widgets/floating_bottom_sheet.dart';
import 'package:totalx_test/features/home/presentation/provider/home_provider.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_action_button.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_avatar_picker.dart';
import 'package:totalx_test/features/home/presentation/widgets/add_user_form_field.dart';

/// Modal bottom sheet for picking an avatar and saving a new user to Firestore.
class AddUserBottomSheet extends StatefulWidget {
  const AddUserBottomSheet({
    super.key,
    required this.homeNotifier,
    this.onPickImage,
  });

  final HomeNotifier homeNotifier;
  final Future<String?> Function()? onPickImage;

  /// Maximum length of the stored name.
  static const int maxNameLength = 120;

  /// Maximum length of the stored contact number.
  static const int maxPhoneLength = 24;

  /// Highest accepted age.
  static const int maxAge = 120;

  /// Shows the add-user bottom sheet UI.
  static Future<void> show(
    BuildContext context, {
    required HomeNotifier homeNotifier,
    Future<String?> Function()? onPickImage,
  }) {
    return showFloatingBottomSheet<void>(
      context: context,
      builder: (_) => AddUserBottomSheet(
        homeNotifier: homeNotifier,
        onPickImage: onPickImage,
      ),
    );
  }

  @override
  State<AddUserBottomSheet> createState() => _AddUserBottomSheetState();
}

class _AddUserBottomSheetState extends State<AddUserBottomSheet> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _imagePicker = ImagePicker();

  /// Characters allowed in a contact number.
  static final RegExp _phonePattern = RegExp(r'^[0-9+\-\s()]+$');

  String? _selectedImagePath;
  String? _nameError;
  String? _ageError;
  String? _phoneError;
  String? _pickerError;

  @override
  void initState() {
    super.initState();
    widget.homeNotifier.clearAddUserError();
    // An image that was recovered after the activity was killed is offered
    // back to the user as the pre-selected avatar.
    _selectedImagePath = PendingImageService.takePendingImagePath();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    if (widget.homeNotifier.state.isAddingUser) return;

    try {
      final path = widget.onPickImage != null
          ? await widget.onPickImage!()
          : (await _imagePicker.pickImage(source: ImageSource.gallery))?.path;

      if (!mounted) return;
      if (path != null && path.isNotEmpty) {
        setState(() {
          _selectedImagePath = path;
          _pickerError = null;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pickerError = 'Could not open the gallery. Please try again.';
      });
    }
  }

  bool _validateInputs() {
    final name = _nameController.text.trim();
    final age = int.tryParse(_ageController.text.trim());
    final phone = _phoneController.text.trim();

    final nameError = name.isEmpty
        ? 'Please enter a name'
        : name.length > AddUserBottomSheet.maxNameLength
        ? 'Name is too long'
        : null;
    final ageError = (age == null || age <= 0 || age > AddUserBottomSheet.maxAge)
        ? 'Please enter a valid age'
        : null;
    final phoneError = phone.isEmpty
        ? 'Please enter a contact number'
        : phone.length > AddUserBottomSheet.maxPhoneLength
        ? 'Contact number is too long'
        : !_phonePattern.hasMatch(phone)
        ? 'Please enter a valid contact number'
        : null;

    setState(() {
      _nameError = nameError;
      _ageError = ageError;
      _phoneError = phoneError;
    });

    return nameError == null && ageError == null && phoneError == null;
  }

  Future<void> _handleSave() async {
    if (!_validateInputs()) return;

    final name = _nameController.text.trim();
    final age = int.parse(_ageController.text.trim());
    final phone = _phoneController.text.trim();

    final success = await widget.homeNotifier.addUser(
      name: name,
      age: age,
      phone: phone,
      imagePath: _selectedImagePath,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop();
      SnackbarService.showSuccess('Contact added successfully.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.homeNotifier,
      builder: (context, _) {
        final state = widget.homeNotifier.state;
        final isSaving = state.isAddingUser;
        final submitError = state.addUserErrorMessage ?? _pickerError;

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
                const Text('Add A New Contact', style: AppTheme.addUserTitleStyle),
                const SizedBox(height: 14),
                Center(
                  child: AddUserAvatarPicker(
                    imagePath: _selectedImagePath,
                    onTap: _pickImageFromGallery,
                  ),
                ),
                const SizedBox(height: 16),
                AddUserFormField(
                  label: 'Name',
                  hintText: 'Enter name',
                  controller: _nameController,
                  errorText: _nameError,
                  enabled: !isSaving,
                  keyboardType: TextInputType.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLength: AddUserBottomSheet.maxNameLength,
                  onChanged: (_) {
                    if (_nameError != null) {
                      setState(() => _nameError = null);
                    }
                  },
                ),
                const SizedBox(height: 12),
                AddUserFormField(
                  label: 'Age',
                  hintText: 'Enter age',
                  controller: _ageController,
                  errorText: _ageError,
                  enabled: !isSaving,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) {
                    if (_ageError != null) {
                      setState(() => _ageError = null);
                    }
                  },
                ),
                const SizedBox(height: 12),
                AddUserFormField(
                  label: 'Contact Number',
                  hintText: 'Enter contact number',
                  controller: _phoneController,
                  errorText: _phoneError,
                  enabled: !isSaving,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_phoneError != null) {
                      setState(() => _phoneError = null);
                    }
                  },
                ),
                if (submitError != null) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(submitError, style: AppTheme.addUserErrorStyle),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AddUserActionButton(
                      label: 'Cancel',
                      backgroundColor: AppTheme.addUserCancelButtonBg,
                      textStyle: AppTheme.addUserCancelButtonStyle,
                      enabled: !isSaving,
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    const SizedBox(width: 8),
                    AddUserActionButton(
                      label: 'Save',
                      backgroundColor: AppTheme.addUserSaveButtonBg,
                      textStyle: AppTheme.addUserSaveButtonStyle,
                      isLoading: isSaving,
                      onTap: _handleSave,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
