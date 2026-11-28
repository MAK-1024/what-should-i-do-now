import 'package:flutter/material.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/sections/category_form_scaffold.dart';

/// Full-screen edit category subpage matching [AddCategoryPage] with a save-changes button.
class EditCategoryPage extends StatelessWidget {
  const EditCategoryPage({
    super.key,
    required this.category,
    this.taskCount = 0,
  });

  final Category category;
  final int taskCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CategoryFormScaffold(
      appBarTitle: l10n.editCategory,
      submitLabel: l10n.saveChanges,
      initialCategory: category,
      taskCount: taskCount,
      onSubmit: (
        CategoryCubit cubit,
        String name,
        String colorHex,
        String iconKey,
      ) =>
          cubit.updateCategory(
        category.copyWith(name: name, color: colorHex, icon: iconKey),
      ),
    );
  }
}
