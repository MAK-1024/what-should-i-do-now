import 'package:flutter/material.dart';

import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/shared/widgets/wsid_field_label.dart';

/// Bordered app-wide text input with an optional label and required indicator.
class WsidTextField extends StatelessWidget {
  const WsidTextField({
    super.key,
    required this.controller,
    this.label,
    required this.hintText,
    required this.prefixIcon,
    this.prefixIconColor,
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.onToggleObscure,
    this.onFieldSubmitted,
    this.validator,
    this.showLabel = true,
    this.isRequired = true,
    this.onChanged,
    this.suffixIcon,
    this.isTextArea = false,
    this.readOnly = false,
  });

  final TextEditingController controller;
  final String? label;
  final String hintText;
  final IconData prefixIcon;
  final Color? prefixIconColor;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final VoidCallback? onToggleObscure;
  final void Function(String)? onFieldSubmitted;
  final String? Function(String?)? validator;
  final bool showLabel;
  final bool isRequired;
  final void Function(String)? onChanged;
  final Widget? suffixIcon;
  final bool isTextArea;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final Color iconColor = prefixIconColor ?? brand.iconMuted;
    final TextStyle hintStyle =
        context.typo.body.copyWith(color: brand.hintText);

    final Widget? resolvedSuffix = suffixIcon ??
        (onToggleObscure == null
            ? null
            : IconButton(
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: brand.iconMuted,
                  size: 24,
                ),
                onPressed: onToggleObscure,
              ));

    final Widget field = TextFormField(
      controller: controller,
      readOnly: readOnly,
      minLines: isTextArea ? 4 : 1,
      maxLines: isTextArea ? 6 : 1,
      textAlignVertical:
          isTextArea ? TextAlignVertical.top : TextAlignVertical.center,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      style: context.typo.body.copyWith(color: brand.fieldValue),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: hintStyle,
        filled: true,
        fillColor: brand.inputFill,
        contentPadding: isTextArea
            ? const EdgeInsetsDirectional.fromSTEB(48, 16, 16, 16)
            : const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIcon: isTextArea
            ? null
            : Icon(prefixIcon, color: iconColor, size: 24),
        suffixIcon: resolvedSuffix,
        border: OutlineInputBorder(
          borderRadius: context.radius.md,
          borderSide: BorderSide(color: brand.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: context.radius.md,
          borderSide: BorderSide(color: brand.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: context.radius.md,
          borderSide: BorderSide(
            color: brand.inputBorderFocused,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: context.radius.md,
          borderSide: BorderSide(color: context.colors.error),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showLabel)
          WsidFieldLabel(label: label ?? '', isRequired: isRequired),
        if (isTextArea)
          Stack(
            children: <Widget>[
              field,
              PositionedDirectional(
                start: 14,
                top: 14,
                child: IgnorePointer(
                  child: Icon(prefixIcon, color: iconColor, size: 24),
                ),
              ),
            ],
          )
        else
          field,
      ],
    );
  }
}
