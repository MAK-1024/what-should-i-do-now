import 'package:flutter/material.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/widgets/categories_page_widgets/sections/category_form_scaffold.dart';

/// Full-screen create category subpage (`337:1912`).
class AddCategoryPage extends StatelessWidget {
  const AddCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CategoryFormScaffold(
      appBarTitle: l10n.addCategory,
      submitLabel: l10n.saveCategory,
      onSubmit: (
        CategoryCubit cubit,
        String name,
        String colorHex,
        String iconKey,
      ) =>
          cubit.createCategory(name: name, color: colorHex, icon: iconKey),
    );
  }
}
