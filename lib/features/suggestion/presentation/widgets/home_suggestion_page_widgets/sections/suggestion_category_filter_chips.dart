import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';

/// Horizontal scrollable category filter chips for the Decide ("Pick for me") view.
class SuggestionCategoryFilterChips extends StatelessWidget {
  const SuggestionCategoryFilterChips({
    super.key,
    required this.categories,
    required this.selectedCategoryId,
    required this.onSelectCategory,
    this.enabled = true,
  });

  final List<Category> categories;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelectCategory;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
          child: Text(
            l10n.filterByCategoryHint,
            textAlign: TextAlign.start,
            style: context.typo.body.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: brand.bodyText,
              letterSpacing: 0.2,
            ),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: <Widget>[
              _CategoryChipItem(
                key: const ValueKey<String>('suggestion-chip-all'),
                label: l10n.allCategoriesFilter,
                icon: Icons.apps_rounded,
                selected: selectedCategoryId == null,
                enabled: enabled,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onSelectCategory(null);
                },
              ),
              for (final Category category in categories)
                _CategoryChipItem(
                  key: ValueKey<String>('suggestion-chip-${category.id}'),
                  label: category.name,
                  icon: CategoryAppearance.iconForKey(category.icon).icon,
                  accentColor:
                      CategoryAppearance.colorForHex(category.color).swatchColor,
                  selected: selectedCategoryId == category.id,
                  enabled: enabled,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onSelectCategory(category.id);
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CategoryChipItem extends StatelessWidget {
  const _CategoryChipItem({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.accentColor,
  });

  final String label;
  final IconData icon;
  final Color? accentColor;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final bool isLight = context.isLightTheme;

    const Color selectedBg = AppColors.primary; // #52796F
    final Color unselectedBg = isLight
        ? Colors.white.withValues(alpha: 0.92)
        : context.colors.surfaceContainerHighest.withValues(alpha: 0.7);
    final Color unselectedBorder = isLight
        ? const Color(0xFFD6E2DC)
        : context.colors.outlineVariant;

    final Color foregroundColor = selected
        ? Colors.white
        : (isLight ? AppColors.primaryDark : brand.headlineText);

    final Color iconColor = selected
        ? Colors.white
        : (accentColor != null
            ? (isLight ? AppColors.primary : accentColor!)
            : AppColors.primary);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: AnimatedOpacity(
        duration: AppMotion.of(context, AppMotion.fast),
        opacity: enabled ? 1.0 : 0.6,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(22),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.fast),
              curve: AppMotion.standard,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: selected ? selectedBg : unselectedBg,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: selected ? selectedBg : unselectedBorder,
                  width: 1.2,
                ),
                boxShadow: selected
                    ? <BoxShadow>[
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (!selected && accentColor != null) ...<Widget>[
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: accentColor!.withValues(alpha: 0.28),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 13,
                        color: isLight ? AppColors.primaryDark : accentColor,
                      ),
                    ),
                  ] else ...<Widget>[
                    Icon(
                      icon,
                      size: 16,
                      color: iconColor,
                    ),
                  ],
                  const SizedBox(width: 7),
                  Text(
                    label,
                    style: context.typo.body.copyWith(
                      fontSize: 13.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                      color: foregroundColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
