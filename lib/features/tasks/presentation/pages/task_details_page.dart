import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/external_link_launcher.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/features/tasks/presentation/pages/edit_task_page.dart';
import 'package:wsidappp/features/tasks/presentation/task_flow_navigation.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/cards/link_preview.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/cards/task_detail_hero_card.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/cards/task_detail_info_card.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';

/// Task details (`333:1716`).
class TaskDetailsPage extends StatelessWidget {
  const TaskDetailsPage({super.key, required this.task});

  final Task task;

  Category? _category(CategoryState state) => state.maybeWhen(
    loaded: (List<Category> categories, _) {
      for (final Category item in categories) {
        if (item.id == task.categoryId) return item;
      }
      return null;
    },
    orElse: () => null,
  );

  Future<void> _openEdit(BuildContext context, Task current) async {
    await Navigator.of(context, rootNavigator: true).push<Task?>(
      MaterialPageRoute<Task?>(
        builder: (_) => MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<TaskListCubit>.value(
              value: context.read<TaskListCubit>(),
            ),
            BlocProvider<CategoryCubit>.value(
              value: context.read<CategoryCubit>(),
            ),
          ],
          child: EditTaskPage(task: current),
        ),
      ),
    );
    if (!context.mounted) return;
    final bool exists =
        context.read<TaskListCubit>().state.taskById(current.id) != null;
    if (!exists) Navigator.of(context).pop();
  }

  Future<void> _openLink(BuildContext context, String url) async {
    if (!await openExternalLink(url)) {
      if (!context.mounted) return;
      WsidSnackBar.showError(context, context.l10n.couldNotOpenLink);
    }
  }

  Future<void> _startTimer(BuildContext context, Task current) async {
    final TaskListCubit cubit = context.read<TaskListCubit>();
    if (current.status == TaskStatus.pending ||
        current.status == TaskStatus.archived) {
      final bool started = await cubit.changeTaskStatus(
        current,
        TaskStatus.inProgress,
      );
      if (!started || !context.mounted) return;
    }
    final Task latest = cubit.state.taskById(current.id) ?? current;
    if (!context.mounted) return;
    await TaskFlowNavigation.openTaskTimer(context, task: latest);
  }

  Future<void> _markDone(BuildContext context, Task current) async {
    final TaskListCubit cubit = context.read<TaskListCubit>();
    if (current.status == TaskStatus.pending ||
        current.status == TaskStatus.archived) {
      final bool started = await cubit.changeTaskStatus(
        current,
        TaskStatus.inProgress,
      );
      if (!started) return;
      final Task? updated = cubit.state.taskById(current.id);
      if (updated == null) return;
      await cubit.changeTaskStatus(updated, TaskStatus.completed);
      return;
    }
    if (current.status == TaskStatus.inProgress) {
      await cubit.changeTaskStatus(current, TaskStatus.completed);
    }
  }

  Future<void> _confirmDelete(BuildContext context, Task current) async {
    final l10n = context.l10n;
    final bool confirmed = await WsidConfirmationDialog.show(
      context,
      title: l10n.deleteTask,
      message: l10n.deleteTaskConfirm(current.title),
      confirmLabel: l10n.delete,
      isDestructive: true,
      mascotAsset: AppAssets.hearbreak,
    );
    if (!confirmed || !context.mounted) return;
    final bool ok = await context.read<TaskListCubit>().deleteTask(current.id);
    if (!context.mounted) return;
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final String localeName = Localizations.localeOf(context).toString();

    return Scaffold(
      backgroundColor: context.brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.screenTaskDetails),
      bottomNavigationBar: BlocBuilder<TaskListCubit, TaskListState>(
        builder: (BuildContext context, TaskListState state) {
          final Task current = state.taskById(task.id) ?? task;
          final bool inProgress = current.status == TaskStatus.inProgress;
          final bool canAct =
              current.status == TaskStatus.pending || inProgress;
          if (!canAct) return const SizedBox.shrink();
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: FilledButton(
                            onPressed: () => _startTimer(context, current),
                            style: FilledButton.styleFrom(
                              backgroundColor: brand.primaryAction,
                              foregroundColor: brand.onPrimaryAction,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: context.radius.lg,
                              ),
                              textStyle: context.typo.title1Bold,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                l10n.startTimer,
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => _markDone(context, current),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: brand.primaryAction,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              side: BorderSide(color: brand.primaryAction),
                              shape: RoundedRectangleBorder(
                                borderRadius: context.radius.lg,
                              ),
                              textStyle: context.typo.title1Bold,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                l10n.markDone,
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (inProgress) ...<Widget>[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => context
                          .read<TaskListCubit>()
                          .changeTaskStatus(current, TaskStatus.pending),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: Text(l10n.returnToPending),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      body: BlocBuilder<TaskListCubit, TaskListState>(
        builder: (BuildContext context, TaskListState state) {
          final Task current = state.taskById(task.id) ?? task;
          final String? notes = current.description;
          final String? link = current.link;

          return BlocBuilder<CategoryCubit, CategoryState>(
            builder: (BuildContext context, CategoryState categoryState) {
              final Category? category = _category(categoryState);

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: <Widget>[
                  TaskDetailHeroCard(task: current, category: category),
                  if (notes != null && notes.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      context.sectionHeaderLabel(l10n.notesSection),
                      style: context.sectionHeaderStyle(),
                    ),
                    const SizedBox(height: 10),
                    _NotesCard(text: notes),
                  ],
                  if (link != null && link.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 16),
                    Text(
                      context.sectionHeaderLabel(l10n.linkSection),
                      style: context.sectionHeaderStyle(),
                    ),
                    const SizedBox(height: 10),
                    LinkPreviewCard(
                      url: link,
                      onTap: () => _openLink(context, link),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    context.sectionHeaderLabel(l10n.taskDetailsSection),
                    style: context.sectionHeaderStyle(),
                  ),
                  const SizedBox(height: 10),
                  TaskDetailInfoCard(task: current, localeName: localeName),
                  const SizedBox(height: 16),
                  Center(
                    child: current.status == TaskStatus.completed
                        ? TextButton.icon(
                            onPressed: () => _confirmDelete(context, current),
                            icon: const Icon(Icons.delete_outline),
                            label: Text(l10n.deleteTaskAction),
                            style: TextButton.styleFrom(
                              foregroundColor: brand.destructiveText,
                            ),
                          )
                        : TextButton.icon(
                            onPressed: () => _openEdit(context, current),
                            icon: const Icon(Icons.edit_outlined),
                            label: Text(l10n.editTask),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return BrandSurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Text(
        text,
        style: context.isLightTheme
            ? context.typo.body.copyWith(color: brand.bodyText, height: 1.4)
            : context.txt.bodyMedium,
      ),
    );
  }
}
