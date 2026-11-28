import 'package:flutter/material.dart';

import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';

enum WsidIconButtonVariant {
  filled,
  tonal,
  outlined,
  ghost,
  destructive,
}

enum WsidIconButtonSize {
  small,
  medium,
  large,
}

class WsidIconButton extends StatelessWidget {
  const WsidIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.variant = WsidIconButtonVariant.ghost,
    this.size = WsidIconButtonSize.medium,
    this.iconSize,
    this.foregroundColor,
    this.borderRadius,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final WsidIconButtonVariant variant;
  final WsidIconButtonSize size;
  final double? iconSize;
  final Color? foregroundColor;
  final BorderRadiusGeometry? borderRadius;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final double buttonSize = switch (size) {
      WsidIconButtonSize.small => 36,
      WsidIconButtonSize.medium => 48,
      WsidIconButtonSize.large => 56,
    };
    final double resolvedIconSize = iconSize ??
        switch (size) {
          WsidIconButtonSize.small => 20,
          WsidIconButtonSize.medium => 24,
          WsidIconButtonSize.large => 26,
        };

    final Color foreground = foregroundColor ?? switch (variant) {
      WsidIconButtonVariant.filled ||
      WsidIconButtonVariant.destructive =>
        brand.onPrimaryAction,
      WsidIconButtonVariant.outlined => brand.primaryAction,
      WsidIconButtonVariant.tonal ||
      WsidIconButtonVariant.ghost =>
        context.isLightTheme ? AppColors.green700 : brand.primaryAction,
    };

    final OutlinedBorder baseShape = borderRadius != null
        ? RoundedRectangleBorder(borderRadius: borderRadius!)
        : const CircleBorder();

    final ButtonStyle style = switch (variant) {
      WsidIconButtonVariant.filled => IconButton.styleFrom(
          backgroundColor: brand.primaryAction,
          foregroundColor: foreground,
          disabledBackgroundColor: AppColors.green100,
          disabledForegroundColor: brand.hintText,
          shape: baseShape,
        ),
      WsidIconButtonVariant.tonal => IconButton.styleFrom(
          backgroundColor: brand.chipAddFill,
          foregroundColor: foreground,
          disabledBackgroundColor: brand.cardBorder,
          disabledForegroundColor: brand.hintText,
          shape: baseShape,
        ),
      WsidIconButtonVariant.outlined => IconButton.styleFrom(
          backgroundColor: brand.cardFill,
          foregroundColor: foreground,
          disabledForegroundColor: brand.hintText,
          side: BorderSide(color: brand.primaryAction),
          shape: baseShape,
        ),
      WsidIconButtonVariant.ghost => IconButton.styleFrom(
          foregroundColor: foreground,
          disabledForegroundColor: brand.hintText,
          shape: baseShape,
        ),
      WsidIconButtonVariant.destructive => IconButton.styleFrom(
          backgroundColor: context.colors.error,
          foregroundColor: foreground,
          disabledBackgroundColor: context.colors.errorContainer,
          disabledForegroundColor: brand.hintText,
          shape: baseShape,
        ),
    };

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      style: style,
      iconSize: resolvedIconSize,
      constraints: BoxConstraints.tightFor(
        width: buttonSize,
        height: buttonSize,
      ),
      icon: Icon(icon),
    );
  }
}
