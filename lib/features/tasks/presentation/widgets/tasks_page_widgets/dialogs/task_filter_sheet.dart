import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_selection_chip.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_status_badge.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

/// Filter selection result returned by [TaskFilterSheet].
class TaskFilterResult {
  const TaskFilterResult({
    this.selectedPriorities = const <TaskPriority>{},
    this.selectedCategoryIds = const <String>{},
  });

  final Set<TaskPriority> selectedPriorities;
  final Set<String> selectedCategoryIds;

  bool get isEmpty => selectedPriorities.isEmpty && selectedCategoryIds.isEmpty;
  bool get isNotEmpty => !isEmpty;
}

/// Bottom sheet dialog matching Figma node `493:3154` ("filter").
class TaskFilterSheet extends StatefulWidget {
  const TaskFilterSheet({
    super.key,
    required this.initialPriorities,
    required this.initialCategoryIds,
  });

  final Set<TaskPriority> initialPriorities;
  final Set<String> initialCategoryIds;

  static Future<TaskFilterResult?> show(
    BuildContext context, {
    required Set<TaskPriority> initialPriorities,
    required Set<String> initialCategoryIds,
  }) {
    return showModalBottomSheet<TaskFilterResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => TaskFilterSheet(
        initialPriorities: initialPriorities,
        initialCategoryIds: initialCategoryIds,
      ),
    );
  }

  @override
  State<TaskFilterSheet> createState() => _TaskFilterSheetState();
}

class _TaskFilterSheetState extends State<TaskFilterSheet> {
  late final Set<TaskPriority> _selectedPriorities;
  late final Set<String> _selectedCategoryIds;

  @override
  void initState() {
    super.initState();
    _selectedPriorities = Set<TaskPriority>.from(widget.initialPriorities);
    _selectedCategoryIds = Set<String>.from(widget.initialCategoryIds);
  }

  void _togglePriority(TaskPriority priority) {
    setState(() {
      if (_selectedPriorities.contains(priority)) {
        _selectedPriorities.remove(priority);
      } else {
        _selectedPriorities.add(priority);
      }
    });
  }

  void _toggleCategory(String categoryId) {
    setState(() {
      if (_selectedCategoryIds.contains(categoryId)) {
        _selectedCategoryIds.remove(categoryId);
      } else {
        _selectedCategoryIds.add(categoryId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isLight = context.isLightTheme;
    final List<Category> categories =
        context.select<CategoryCubit, List<Category>>(
      (CategoryCubit cubit) => cubit.state.maybeWhen(
        loaded: (List<Category> cats, _) => cats,
        orElse: () => const <Category>[],
      ),
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        28,
        16,
        MediaQuery.of(context).padding.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        l10n.filterYourTasks,
                        textAlign: TextAlign.center,
                        style: context.typo.h3Bold.copyWith(
                          color: isLight
                              ? AppColors.green800
                              : context.brand.headlineText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.filterYourTasksSubtitle,
                        textAlign: TextAlign.center,
                        style: context.typo.title2.copyWith(
                          color: isLight
                              ? AppColors.grey600
                              : context.brand.bodyText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    l10n.priority,
                    style: context.typo.bodyBold.copyWith(
                      color:
                          isLight ? AppColors.green600 : context.colors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      for (final TaskPriority priority in <TaskPriority>[
                        TaskPriority.high,
                        TaskPriority.medium,
                        TaskPriority.low,
                      ])
                        TaskSelectionChip(
                          label: priority.label(l10n),
                          selected: _selectedPriorities.contains(priority),
                          onTap: () => _togglePriority(priority),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.category,
                    style: context.typo.bodyBold.copyWith(
                      color:
                          isLight ? AppColors.green600 : context.colors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (categories.isEmpty)
                    Text(
                      l10n.noCategoriesTitle,
                      style: context.typo.caption.copyWith(
                        color: context.brand.bodyText,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final Category cat in categories)
                          TaskSelectionChip(
                            label: cat.name,
                            selected: _selectedCategoryIds.contains(cat.id),
                            onTap: () => _toggleCategory(cat.id),
                          ),
                      ],
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          WsidButton(
            label: l10n.apply,
            variant: WsidButtonVariant.primary,
            size: WsidButtonSize.medium,
            onPressed: () {
              Navigator.of(context).pop(
                TaskFilterResult(
                  selectedPriorities: _selectedPriorities,
                  selectedCategoryIds: _selectedCategoryIds,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
