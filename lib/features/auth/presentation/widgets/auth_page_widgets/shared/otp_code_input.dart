import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';

/// 6-digit OTP input rendered always left-to-right ([TextDirection.ltr])
/// for clean numeric entry in both LTR and Arabic RTL locales.
class OtpCodeInput extends StatefulWidget {
  const OtpCodeInput({
    super.key,
    required this.onChanged,
    this.onCompleted,
    this.errorText,
    this.enabled = true,
  });

  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;
  final String? errorText;
  final bool enabled;

  @override
  State<OtpCodeInput> createState() => _OtpCodeInputState();
}

class _OtpCodeInputState extends State<OtpCodeInput> {
  static const int _length = 6;

  late final List<TextEditingController> _controllers =
      List<TextEditingController>.generate(
    _length,
    (_) => TextEditingController(),
  );
  late final List<FocusNode> _focusNodes = List<FocusNode>.generate(
    _length,
    (_) => FocusNode(),
  );

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _currentCode =>
      _controllers.map((TextEditingController c) => c.text).join();

  void _handleChanged(int index, String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 1) {
      // Handle paste of multiple digits
      for (int i = 0; i < _length; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      final int nextFocus = digits.length >= _length ? _length - 1 : digits.length;
      _focusNodes[nextFocus].requestFocus();
    } else {
      _controllers[index].text = digits;
      _controllers[index].selection = TextSelection.collapsed(
        offset: digits.length,
      );
      if (digits.isNotEmpty && index < _length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else if (digits.isEmpty && index > 0) {
        _focusNodes[index - 1].requestFocus();
      }
    }

    final String code = _currentCode;
    widget.onChanged(code);
    if (code.length == _length) {
      widget.onCompleted?.call(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final bool hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List<Widget>.generate(_length, (int index) {
              return SizedBox(
                width: 46,
                height: 54,
                child: TextField(
                  key: ValueKey<String>('otp-box-$index'),
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  enabled: widget.enabled,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  textInputAction: index == _length - 1
                      ? TextInputAction.done
                      : TextInputAction.next,
                  maxLength: 6,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  style: context.typo.h1Bold.copyWith(
                    fontSize: 20,
                    color: brand.headlineText,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    filled: true,
                    fillColor: brand.inputFill,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasError
                            ? context.colors.error
                            : brand.inputBorder,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: hasError
                            ? context.colors.error
                            : brand.inputBorder,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.8,
                      ),
                    ),
                  ),
                  onChanged: (String value) => _handleChanged(index, value),
                ),
              );
            }),
          ),
        ),
        if (hasError) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            widget.errorText!,
            textAlign: TextAlign.start,
            style: context.typo.body.copyWith(
              fontSize: 12.5,
              color: context.colors.error,
            ),
          ),
        ],
      ],
    );
  }
}
