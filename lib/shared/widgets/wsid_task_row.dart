import 'package:flutter/material.dart';

import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';

enum WsidTaskRowVariant {
  defaultRow,
  completed,
}

/// Standalone task card row matching Figma component `191:2298`.
class WsidTaskRow extends StatelessWidget {
  const WsidTaskRow({
    super.key,
    required this.title,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.onTap,
    this.categoryForegroundColor,
    this.durationLabel,
    this.repeatLabel,
    this.onStartTimer,
    this.onMarkDone,
    this.startTimerTooltip,
    this.markDoneTooltip,
    this.variant = WsidTaskRowVariant.defaultRow,
  });

  final String title;
  final String categoryName;
  final Color categoryColor;
  final Color? categoryForegroundColor;
  final IconData categoryIcon;
  final String? durationLabel;
  final String? repeatLabel;
  final VoidCallback onTap;
  final VoidCallback? onStartTimer;
  final VoidCallback? onMarkDone;
  final String? startTimerTooltip;
  final String? markDoneTooltip;
  final WsidTaskRowVariant variant;

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = variant == WsidTaskRowVariant.completed;
    final bool isLight = context.isLightTheme;
    final brand = context.brand;

    final Color titleColor = isCompleted
        ? (isLight ? AppColors.grey500 : AppColors.darkTextSecondary)
        : (isLight ? AppColors.green900 : AppColors.darkTextPrimary);
    final Color badgeColor = isLight
        ? (categoryForegroundColor ?? AppColors.green600)
        : brand.primaryAction;
    final Color metaColor =
        isLight ? AppColors.grey500 : AppColors.darkTextSecondary;
    final Color iconFg = isLight
        ? (categoryForegroundColor ?? AppColors.grey700)
        : brand.iconOnTint;

    return BrandSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: brand.categoryIconCircle(categoryColor),
              borderRadius: context.radius.md,
            ),
            child: Icon(
              categoryIcon,
              size: 24,
              color: iconFg,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.bodyBold.copyWith(
                    color: titleColor,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: titleColor,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        categoryName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typo.captionBold.copyWith(
                          color: badgeColor,
                        ),
                      ),
                    ),
                    if (durationLabel != null &&
                        durationLabel!.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 8),
                      Text(
                        '-',
                        style: context.typo.caption.copyWith(color: metaColor),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        durationLabel!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.typo.caption.copyWith(color: metaColor),
                      ),
                    ],
                    if (repeatLabel != null &&
                        repeatLabel!.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 8),
                      Icon(Icons.repeat_rounded, size: 13, color: badgeColor),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          repeatLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.typo.captionBold.copyWith(
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!isCompleted && (onStartTimer != null || onMarkDone != null)) ...<Widget>[
            if (onStartTimer != null)
              IconButton(
                onPressed: onStartTimer,
                tooltip: startTimerTooltip,
                icon: const Icon(Icons.timer_outlined, size: 20),
                color: brand.primaryAction,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                visualDensity: VisualDensity.compact,
              ),
            if (onMarkDone != null)
              IconButton(
                onPressed: onMarkDone,
                tooltip: markDoneTooltip,
                icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                color: brand.primaryAction,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                visualDensity: VisualDensity.compact,
              ),
          ],
          Icon(
            Icons.chevron_right_rounded,
            size: 24,
            color: metaColor,
          ),
        ],
      ),
    );
  }
}
