import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';

/// Category tile in the 2-column grid matching the soft-card design system.
class CategoryGridCard extends StatelessWidget {
  const CategoryGridCard({
    super.key,
    required this.category,
    required this.taskCount,
    this.onTap,
    this.onLongPress,
    this.onMorePressed,
  });

  final Category category;
  final int taskCount;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isLight = context.isLightTheme;

    final CategoryColorOption colorOption =
        CategoryAppearance.colorForHex(category.color);
    final CategoryIconOption iconOption =
        CategoryAppearance.iconForKey(category.icon);

    final Color iconContainerColor = isLight
        ? colorOption.swatchColor.withValues(alpha: 0.22)
        : colorOption.swatchColor.withValues(alpha: 0.18);

    final Color iconAccentColor = isLight
        ? (colorOption.selectedRingColor ??
            HSLColor.fromColor(colorOption.swatchColor)
                .withLightness(0.32)
                .withSaturation(0.45)
                .toColor())
        : colorOption.swatchColor;

    final BorderRadius borderRadius = BorderRadius.circular(18);

    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : context.colors.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: isLight
              ? const Color(0xFFE8ECEA)
              : context.colors.outlineVariant,
        ),
        boxShadow: isLight
            ? <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconContainerColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        iconOption.icon,
                        size: 22,
                        color: iconAccentColor,
                      ),
                    ),
                    if (onMorePressed != null)
                      IconButton(
                        onPressed: onMorePressed,
                        icon: Icon(
                          Icons.more_horiz,
                          size: 20,
                          color: isLight
                              ? brand.bodyText
                              : context.colors.onSurfaceVariant,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 28,
                        ),
                        visualDensity: VisualDensity.compact,
                        tooltip: l10n.editCategory,
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      category.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: context.typo.title1Bold.copyWith(
                        fontSize: 15.5,
                        color: isLight
                            ? AppColors.primaryDark
                            : brand.headlineText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.taskCount(taskCount),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: context.typo.body.copyWith(
                        fontSize: 12.5,
                        color: isLight
                            ? brand.bodyText
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
