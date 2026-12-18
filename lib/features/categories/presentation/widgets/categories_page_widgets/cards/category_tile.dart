import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';

/// Card tile representing a single category with deletion confirmation action.
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.category,
    required this.categoryCubit,
  });

  final Category category;
  final CategoryCubit categoryCubit;

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    TaskListCubit? taskListCubit;
    int taskCount = 0;
    try {
      taskListCubit = context.read<TaskListCubit>();
      taskCount = taskListCubit.state.maybeWhen(
        loaded: (List<Task> items, _, _, _, _, _) =>
            items.where((Task t) => t.categoryId == category.id).length,
        orElse: () => 0,
      );
    } catch (_) {}
    final bool confirmed = await WsidConfirmationDialog.show(
      context,
      title: l10n.deleteCategory,
      message: l10n.deleteCategoryConfirm(category.name, taskCount: taskCount),
      confirmLabel: l10n.delete,
      isDestructive: true,
      mascotAsset: AppAssets.hearbreak,
    );

    if (confirmed) {
      await categoryCubit.deleteCategory(category.id);
      await taskListCubit?.loadTasks();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = AppColors.parseHexColor(category.color) ?? AppColors.primary;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
      shape: RoundedRectangleBorder(
        borderRadius: context.radius.md,
        side: const BorderSide(color: AppColors.outline),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 4.0,
        ),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.folder,
            color: color,
            size: 20,
          ),
        ),
        title: Text(
          category.name,
          style: context.txt.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        trailing: IconButton(
          icon: Icon(
            Icons.delete_outline,
            color: context.colors.error,
          ),
          tooltip: l10n.deleteCategoryTooltip,
          onPressed: () => _confirmDelete(context),
        ),
      ),
    );
  }
}
