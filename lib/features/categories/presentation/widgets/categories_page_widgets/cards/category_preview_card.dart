import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/cards/category_grid_card.dart';

/// Live preview box on the Add Category form rendering a real [CategoryGridCard].
class CategoryPreviewCard extends StatelessWidget {
  const CategoryPreviewCard({
    super.key,
    required this.name,
    required this.color,
    required this.iconKey,
    this.taskCount = 0,
  });

  final String name;
  final CategoryColorOption color;
  final String iconKey;
  final int taskCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String displayName =
        name.trim().isEmpty ? l10n.categoryNamePlaceholder : name.trim();
    final DateTime now = DateTime.now();

    final Category previewCategory = Category(
      id: 'preview',
      userId: 'preview',
      name: displayName,
      color: color.storageHex,
      icon: iconKey,
      createdAt: now,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 20,
        vertical: 20,
      ),
      decoration: BoxDecoration(
        color: context.isLightTheme
            ? AppColors.primary.withValues(alpha: 0.07)
            : context.colors.surfaceContainerHighest.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Center(
        child: SizedBox(
          width: 176,
          height: 146,
          child: CategoryGridCard(
            category: previewCategory,
            taskCount: taskCount,
          ),
        ),
      ),
    );
  }
}
