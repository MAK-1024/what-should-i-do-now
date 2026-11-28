import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/features/tasks/presentation/task_flow_navigation.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/dialogs/task_filter_sheet.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/sections/task_group_list_section.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/sections/task_search_bar.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_status_badge.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';
import 'package:wsidappp/shared/widgets/wsid_tab_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_task_banner.dart';

/// Tasks backlog divided into 'to do' (pending) and 'done' (completed) tabs.
class TasksPage extends StatefulWidget {
  const TasksPage({super.key});

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  static const EdgeInsets _hPadding = EdgeInsets.symmetric(horizontal: 20);
  int _selectedTabIndex = 0;
  final Set<TaskPriority> _selectedPriorities = <TaskPriority>{};
  final Set<String> _selectedCategoryIds = <String>{};

  bool get _hasActiveFilters =>
      _selectedPriorities.isNotEmpty || _selectedCategoryIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _resetFilters();
    _refresh();
  }

  void _resetFilters() {
    setState(() {
      _selectedPriorities.clear();
      _selectedCategoryIds.clear();
    });
    final TaskListCubit cubit = context.read<TaskListCubit>();
    cubit.setStatusFilter(null);
    cubit.setCategoryFilter(null);
    cubit.setSearchQuery('');
  }

  Future<void> _refresh() => Future.wait(<Future<void>>[
    context.read<TaskListCubit>().loadTasks(),
    context.read<CategoryCubit>().loadCategories(),
  ]);

  Future<void> _openFilterSheet() async {
    final TaskFilterResult? result = await TaskFilterSheet.show(
      context,
      initialPriorities: _selectedPriorities,
      initialCategoryIds: _selectedCategoryIds,
    );
    if (result != null && mounted) {
      setState(() {
        _selectedPriorities
          ..clear()
          ..addAll(result.selectedPriorities);
        _selectedCategoryIds
          ..clear()
          ..addAll(result.selectedCategoryIds);
      });
    }
  }

  void _removeCategoryFilter(String categoryId) {
    setState(() {
      _selectedCategoryIds.remove(categoryId);
    });
  }

  void _removePriorityFilter(TaskPriority priority) {
    setState(() {
      _selectedPriorities.remove(priority);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Task? activeTask = context.select<TaskListCubit, Task?>((
      TaskListCubit cubit,
    ) {
      return cubit.state.mapOrNull(
        loaded: (l) {
          for (final Task task in l.tasks) {
            if (task.status == TaskStatus.inProgress) return task;
          }
          return null;
        },
      );
    });

    final Map<String, Category> categoriesById = context
        .select<CategoryCubit, Map<String, Category>>((CategoryCubit cubit) {
          return cubit.state.maybeWhen(
            loaded: (categories, _) => <String, Category>{
              for (final category in categories) category.id: category,
            },
            orElse: () => const <String, Category>{},
          );
        });

    final isToDoTab = _selectedTabIndex == 0;

    return Scaffold(
      appBar: WsidAppBar.main(title: l10n.myTasks),
      body: BlocListener<TaskListCubit, TaskListState>(
        listenWhen: (_, TaskListState current) =>
            current.mapOrNull(loaded: (l) => l.actionErrorMessage) != null,
        listener: (BuildContext context, TaskListState state) {
          final String? message = state.mapOrNull(
            loaded: (l) => l.actionErrorMessage,
          );
          if (message == null) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: context.colors.error,
            ),
          );
          context.read<TaskListCubit>().clearActionError();
        },
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(top: 16, bottom: 32),
              children: <Widget>[
                // 1. Search Bar & Filter Icon Button (Figma: 494:3359)
                Padding(
                  padding: _hPadding,
                  child: Row(
                    children: <Widget>[
                      const Expanded(child: TaskSearchBar()),
                      const SizedBox(width: 12),
                      WsidIconButton(
                        icon: Icons.filter_alt_outlined,
                        tooltip: 'Filter',
                        variant: _hasActiveFilters
                            ? WsidIconButtonVariant.filled
                            : WsidIconButtonVariant.outlined,
                        size: WsidIconButtonSize.medium,
                        borderRadius: context.radius.md,
                        onPressed: _openFilterSheet,
                      ),
                    ],
                  ),
                ),

                // 2. Active Filter Row (Figma: 494:3531)
                if (_hasActiveFilters) ...<Widget>[
                  const SizedBox(height: 16),
                  Padding(
                    padding: _hPadding,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: <Widget>[
                                for (final String catId in _selectedCategoryIds)
                                  if (categoriesById.containsKey(
                                    catId,
                                  )) ...<Widget>[
                                    _ActiveCategoryBadge(
                                      category: categoriesById[catId],
                                      onRemove: () =>
                                          _removeCategoryFilter(catId),
                                    ),
                                    const SizedBox(width: 12),
                                  ],
                                for (final TaskPriority priority
                                    in _selectedPriorities) ...<Widget>[
                                  _ActivePriorityBadge(
                                    priority: priority,
                                    onRemove: () =>
                                        _removePriorityFilter(priority),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _resetFilters,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: AppColors.green500,
                            textStyle: context.typo.title1Bold,
                          ),
                          child: Text(l10n.resetFilter),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                // 3. Task Banner (in-progress or empty prompt)
                Padding(
                  padding: _hPadding,
                  child: activeTask != null
                      ? WsidTaskBanner(
                          label: l10n.inProgress,
                          title: activeTask.title,
                          subtitle:
                              categoriesById[activeTask.categoryId]?.name ??
                              l10n.uncategorized,
                          actionLabel: l10n.startTask,
                          onAction: () => TaskFlowNavigation.openTaskDetails(
                            context,
                            task: activeTask,
                          ),
                        )
                      : WsidTaskBanner(
                          label: l10n.inProgress,
                          title: l10n.noTaskInProgress,
                          subtitle: l10n.noTaskInProgressSubtitle,
                          actionLabel: l10n.suggestTaskAction,
                          onAction: () =>
                              GoRouter.maybeOf(context)?.go(RouteList.home),
                        ),
                ),
                const SizedBox(height: 20),

                // 4. Tab Bar: "to do" | "done"
                Padding(
                  padding: _hPadding,
                  child: WsidTabBar(
                    labels: <String>[l10n.toDo, l10n.done],
                    selectedIndex: _selectedTabIndex,
                    onChanged: (int index) {
                      setState(() => _selectedTabIndex = index);
                    },
                  ),
                ),
                const SizedBox(height: 20),

                // 5. Tab Content: Either 'to do' (pending) or 'done' (completed)
                Padding(
                  padding: _hPadding,
                  child: TaskGroupListSection(
                    targetStatus: isToDoTab
                        ? TaskStatus.pending
                        : TaskStatus.completed,
                    selectedPriorities: _selectedPriorities,
                    selectedCategoryIds: _selectedCategoryIds,
                    onResetFilters: _resetFilters,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Active filter chip for category matching Figma node `494:3519`
class _ActiveCategoryBadge extends StatelessWidget {
  const _ActiveCategoryBadge({required this.category, required this.onRemove});

  final Category? category;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorOption = CategoryAppearance.colorForHex(category?.color);
    final String label = category?.name ?? context.l10n.uncategorized;

    return Material(
      color: colorOption.iconCircleColor.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: 14,
                  color: colorOption.foregroundColor,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: context.typo.captionBold.copyWith(
                color: colorOption.foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Active filter chip for priority matching Figma node `494:3527`
class _ActivePriorityBadge extends StatelessWidget {
  const _ActivePriorityBadge({required this.priority, required this.onRemove});

  final TaskPriority priority;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final Color color = priority.color(context);
    final String label = priority.label(context.l10n);

    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            InkWell(
              onTap: onRemove,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: Icon(Icons.close, size: 14, color: color),
              ),
            ),
            const SizedBox(width: 4),
            Text(label, style: context.typo.captionBold.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
