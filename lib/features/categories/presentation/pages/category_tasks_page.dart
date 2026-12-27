import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/category_appearance.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/features/tasks/presentation/pages/task_timer_page.dart';
import 'package:wsidappp/features/tasks/presentation/task_flow_navigation.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/mascot_state_view.dart';
import 'package:wsidappp/shared/widgets/wsid_task_row.dart';

/// Displays all tasks belonging to a single [Category] split into To Do and Done tabs.
class CategoryTasksPage extends StatelessWidget {
  const CategoryTasksPage({
    super.key,
    required this.category,
  });

  final Category category;

  Future<void> _startTimer(BuildContext context, Task task) async {
    final TaskListCubit taskListCubit = context.read<TaskListCubit>();
    await Navigator.of(context, rootNavigator: true).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskTimerPage(task: task),
      ),
    );
    if (context.mounted) {
      await taskListCubit.loadTasks();
    }
  }

  Future<void> _addTask(BuildContext tabContext) async {
    final bool? created = await TaskFlowNavigation.openAddTask(
      tabContext,
      initialCategoryId: category.id,
    );
    if (created == true && tabContext.mounted) {
      DefaultTabController.maybeOf(tabContext)?.animateTo(0);
    }
  }

  Future<void> _markDone(BuildContext tabContext, Task task) async {
    final bool succeeded = await tabContext
        .read<TaskListCubit>()
        .changeTaskStatus(task, TaskStatus.completed);
    if (succeeded && tabContext.mounted) {
      DefaultTabController.maybeOf(tabContext)?.animateTo(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final CategoryColorOption colorOption =
        CategoryAppearance.colorForHex(category.color);
    final CategoryIconOption iconOption =
        CategoryAppearance.iconForKey(category.icon);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: brand.pageBackground,
        appBar: WsidAppBar.sub(title: category.name),
        floatingActionButton: Builder(
          builder: (BuildContext fabContext) => FloatingActionButton(
            key: const ValueKey<String>('category-add-task-fab'),
            backgroundColor: brand.primaryAction,
            foregroundColor: context.colors.onPrimary,
            tooltip: l10n.addTask,
            onPressed: () => _addTask(fabContext),
            child: const Icon(Icons.add_rounded),
          ),
        ),
        body: Column(
          children: <Widget>[
            Container(
              color: Theme.of(context).appBarTheme.backgroundColor,
              child: TabBar(
                labelColor: brand.primaryAction,
                unselectedLabelColor: brand.bodyText,
                indicatorColor: brand.primaryAction,
                indicatorWeight: 2.5,
                tabs: <Widget>[
                  Tab(text: l10n.toDo),
                  Tab(text: l10n.done),
                ],
              ),
            ),
            Expanded(
              child: BlocConsumer<TaskListCubit, TaskListState>(
                listenWhen: (_, TaskListState current) =>
                    current.mapOrNull(loaded: (l) => l.actionErrorMessage) !=
                    null,
                listener: (BuildContext context, TaskListState state) {
                  final String? message = state.mapOrNull(
                    loaded: (l) => l.actionErrorMessage,
                  );
                  if (message == null) return;
                  WsidSnackBar.showError(context, message);
                  context.read<TaskListCubit>().clearActionError();
                },
                builder: (BuildContext tabContext, TaskListState state) {
                  final DateTime now = DateTime.now();
                  final List<Task> allTasks = state.maybeWhen(
                    loaded: (List<Task> items, _, _, _, _, _) => items,
                    orElse: () => const <Task>[],
                  );
                  final List<Task> categoryTasks = allTasks
                      .where((Task t) => t.categoryId == category.id)
                      .toList(growable: false);
                  final List<Task> todoTasks = categoryTasks
                      .where(
                        (Task t) =>
                            (t.status == TaskStatus.pending ||
                                t.status == TaskStatus.inProgress) &&
                            (t.nextDueAt == null || !t.nextDueAt!.isAfter(now)),
                      )
                      .toList(growable: false);
                  final List<Task> doneTasks = categoryTasks
                      .where((Task t) => t.status == TaskStatus.completed)
                      .toList(growable: false);

                  return TabBarView(
                    children: <Widget>[
                      _CategoryTaskTabList(
                        tasks: todoTasks,
                        category: category,
                        colorOption: colorOption,
                        iconOption: iconOption,
                        isCompletedTab: false,
                        emptyTitle: l10n.noPendingTasks,
                        emptySubtitle: l10n.noTasksYetSubtitle,
                        onAddTask: () => _addTask(tabContext),
                        onStartTimer: (Task t) => _startTimer(tabContext, t),
                        onMarkDone: (Task t) => _markDone(tabContext, t),
                      ),
                      _CategoryTaskTabList(
                        tasks: doneTasks,
                        category: category,
                        colorOption: colorOption,
                        iconOption: iconOption,
                        isCompletedTab: true,
                        emptyTitle: l10n.noCompletedTasks,
                        emptySubtitle: l10n.noCompletedTasksSubtitle,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryTaskTabList extends StatelessWidget {
  const _CategoryTaskTabList({
    required this.tasks,
    required this.category,
    required this.colorOption,
    required this.iconOption,
    required this.isCompletedTab,
    required this.emptyTitle,
    required this.emptySubtitle,
    this.onAddTask,
    this.onStartTimer,
    this.onMarkDone,
  });

  final List<Task> tasks;
  final Category category;
  final CategoryColorOption colorOption;
  final CategoryIconOption iconOption;
  final bool isCompletedTab;
  final String emptyTitle;
  final String emptySubtitle;
  final VoidCallback? onAddTask;
  final ValueChanged<Task>? onStartTimer;
  final ValueChanged<Task>? onMarkDone;

  String? _repeatBadgeLabel(AppLocalizations l10n, Task item) =>
      switch (item.repeatInterval) {
        RepeatInterval.none => null,
        RepeatInterval.daily => l10n.repeatDaily,
        RepeatInterval.weekly => l10n.repeatWeekly,
        RepeatInterval.monthly => l10n.repeatMonthly,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (tasks.isEmpty) {
      return MascotStateView.empty(
        title: emptyTitle,
        subtitle: emptySubtitle,
        actionLabel: !isCompletedTab && onAddTask != null ? l10n.addTask : null,
        actionIcon: !isCompletedTab && onAddTask != null ? Icons.add_rounded : null,
        onAction: !isCompletedTab ? onAddTask : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 32),
      itemCount: tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        final Task item = tasks[index];
        return WsidTaskRow(
          key: ValueKey<String>(item.id),
          title: item.title,
          categoryName: category.name,
          categoryColor: colorOption.iconCircleColor,
          categoryForegroundColor: colorOption.foregroundColor,
          categoryIcon: iconOption.icon,
          durationLabel: item.estimatedDuration != null
              ? l10n.minutesShort(item.estimatedDuration!)
              : null,
          repeatLabel: _repeatBadgeLabel(l10n, item),
          variant: isCompletedTab
              ? WsidTaskRowVariant.completed
              : WsidTaskRowVariant.defaultRow,
          startTimerTooltip: l10n.startTimer,
          markDoneTooltip: l10n.markDone,
          onStartTimer:
              !isCompletedTab && onStartTimer != null ? () => onStartTimer!(item) : null,
          onMarkDone:
              !isCompletedTab && onMarkDone != null ? () => onMarkDone!(item) : null,
          onTap: () => TaskFlowNavigation.openTaskDetails(
            context,
            task: item,
          ),
        );
      },
    );
  }
}
