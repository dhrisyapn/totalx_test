import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:totalx_test/core/theme/app_theme.dart';

/// Six-box OTP input field with active focus styling and auto-advance.
class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.onChanged,
  });

  final ValueChanged<String> onChanged;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  static const int _length = 6;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(_length, (_) => TextEditingController());
    _focusNodes = List.generate(
      _length,
      (index) => FocusNode(
        onKeyEvent: (node, event) => _handleKeyEvent(index, event),
      )..addListener(_onFocusChange),
    );
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.removeListener(_onFocusChange);
      node.dispose();
    }
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  KeyEventResult _handleKeyEvent(int index, KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace &&
        _controllers[index].text.isEmpty &&
        index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      _notifyChange();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onBoxChanged(int index, String value) {
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      for (var i = 0; i < _length; i++) {
        final targetIndex = index + i;
        if (targetIndex >= _length) break;
        _controllers[targetIndex].text = i < digits.length ? digits[i] : '';
      }
      final nextIndex = (index + digits.length).clamp(0, _length - 1);
      _focusNodes[nextIndex].requestFocus();
    } else if (value.isNotEmpty && index < _length - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    _notifyChange();
  }

  void _notifyChange() {
    final code = _controllers.map((c) => c.text).join();
    widget.onChanged(code);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('6-digit code', style: AppTheme.loginFieldLabelStyle),
        const SizedBox(height: 8),
        Row(
          children: List.generate(_length, (index) {
            final isFocused = _focusNodes[index].hasFocus;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < _length - 1 ? 8 : 0),
                child: Container(
                  height: AppTheme.otpBoxHeight,
                  decoration: BoxDecoration(
                    color: AppTheme.homeCardBackground,
                    borderRadius: BorderRadius.circular(AppTheme.otpBoxRadius),
                    border: Border.all(
                      color: isFocused
                          ? AppTheme.otpAccentBlue
                          : AppTheme.otpBoxBorder,
                      width: isFocused ? 2 : 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: TextField(
                    controller: _controllers[index],
                    focusNode: _focusNodes[index],
                    autofocus: index == 0,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    maxLength: 6,
                    cursorColor: AppTheme.otpAccentBlue,
                    cursorWidth: 2,
                    cursorHeight: 22,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: AppTheme.otpDigitTextStyle,
                    decoration: const InputDecoration(
                      counterText: '',
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    onChanged: (value) => _onBoxChanged(index, value),
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
