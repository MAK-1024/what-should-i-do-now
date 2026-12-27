import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';

enum WsidSnackBarType { success, error, info }

/// Unified floating SnackBar helper used across the entire app so every
/// confirmation, error, and info toast shares a consistent, high-contrast
/// appearance distinct from primary green buttons.
abstract final class WsidSnackBar {
  static const Color _neutralBg = Color(0xFF1E293B);
  static const Color _errorBg = Color(0xFF991B1B);
  static const Color _darkBorder = Color(0xFF334155);

  static void showSuccess(BuildContext context, String message) {
    _show(context, message: message, type: WsidSnackBarType.success);
  }

  static void showError(BuildContext context, String message) {
    _show(context, message: message, type: WsidSnackBarType.error);
  }

  static void showInfo(BuildContext context, String message) {
    _show(context, message: message, type: WsidSnackBarType.info);
  }

  static void _show(
    BuildContext context, {
    required String message,
    required WsidSnackBarType type,
  }) {
    final ScaffoldMessengerState? messenger =
        ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final (IconData icon, Color iconColor, Color bgColor, Color borderColor) =
        switch (type) {
      WsidSnackBarType.success => (
          Icons.check_circle_rounded,
          const Color(0xFF34D399),
          _neutralBg,
          _darkBorder,
        ),
      WsidSnackBarType.error => (
          Icons.error_outline_rounded,
          const Color(0xFFFCA5A5),
          _errorBg,
          const Color(0xFFEF4444),
        ),
      WsidSnackBarType.info => (
          Icons.info_outline_rounded,
          AppColors.accent,
          _neutralBg,
          _darkBorder,
        ),
    };

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bgColor,
          elevation: 4,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: borderColor, width: 1),
          ),
          content: Row(
            children: <Widget>[
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
