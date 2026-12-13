import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_state.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/sections/task_form_body.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';

/// Add Task Bottom Sheet matching the fields of [AddTaskPage] via [TaskFormBody].
class AddTaskBottomSheet extends StatefulWidget {
  const AddTaskBottomSheet({
    super.key,
    required this.taskListCubit,
    required this.categoryCubit,
    this.initialCategoryId,
  });

  final TaskListCubit taskListCubit;
  final CategoryCubit categoryCubit;
  final String? initialCategoryId;

  static Future<void> show(
    BuildContext context, {
    required TaskListCubit taskListCubit,
    required CategoryCubit categoryCubit,
    String? initialCategoryId,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 600),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskBottomSheet(
        taskListCubit: taskListCubit,
        categoryCubit: categoryCubit,
        initialCategoryId: initialCategoryId,
      ),
    );
  }

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  static const int _maxPendingTasks = 2;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  String? _selectedCategoryId;
  TaskPriority _selectedPriority = TaskPriority.low;
  int? _selectedDurationMinutes = 20;
  RepeatInterval _selectedRepeatInterval = RepeatInterval.none;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final List<Category> categories = widget.categoryCubit.state.maybeWhen(
      loaded: (List<Category> cats, _) => cats,
      orElse: () => const <Category>[],
    );
    if (widget.initialCategoryId != null &&
        categories.any((Category c) => c.id == widget.initialCategoryId)) {
      _selectedCategoryId = widget.initialCategoryId;
    } else if (categories.isNotEmpty) {
      _selectedCategoryId = categories.first.id;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  int _pendingTaskCount(TaskListState state) {
    return state.maybeWhen(
      loaded: (List<Task> tasks, _, _, _, _, _) =>
          tasks.where((Task t) => t.status == TaskStatus.pending).length,
      orElse: () => 0,
    );
  }

  String? _nullIfBlank(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _submit({required bool isLimitReached}) async {
    if (isLimitReached) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) return;

    setState(() => _isSaving = true);

    final bool ok = await widget.taskListCubit.createTask(
      categoryId: _selectedCategoryId!,
      title: _titleController.text.trim(),
      description: _nullIfBlank(_notesController.text),
      priority: _selectedPriority,
      estimatedDuration: _selectedDurationMinutes,
      link: _nullIfBlank(_linkController.text),
      repeatInterval: _selectedRepeatInterval,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      final l10n = context.l10n;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.taskAddedSuccess),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isLight = context.isLightTheme;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final double maxHeight = MediaQuery.of(context).size.height * 0.9;

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<TaskListCubit>.value(value: widget.taskListCubit),
        BlocProvider<CategoryCubit>.value(value: widget.categoryCubit),
      ],
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Container(
          decoration: BoxDecoration(
            color: isLight ? Colors.white : context.colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                20,
                12,
                20,
                bottomInset + 20,
              ),
              child: BlocBuilder<TaskListCubit, TaskListState>(
                builder: (BuildContext context, TaskListState taskState) {
                  final int pendingCount = _pendingTaskCount(taskState);
                  final bool isLimitReached = pendingCount >= _maxPendingTasks;

                  return BlocBuilder<CategoryCubit, CategoryState>(
                    builder:
                        (BuildContext context, CategoryState categoryState) {
                      final List<Category> categories = categoryState.maybeWhen(
                        loaded: (List<Category> cats, _) => cats,
                        orElse: () => const <Category>[],
                      );
                      if (_selectedCategoryId == null &&
                          categories.isNotEmpty) {
                        _selectedCategoryId = categories.first.id;
                      }

                      return Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            // Drag handle
                            Center(
                              child: Container(
                                width: 36,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: isLight
                                      ? const Color(0xFFD5DDD9)
                                      : context.colors.outlineVariant,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Header row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.add_task_rounded,
                                    size: 22,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.addTaskTitle,
                                        textAlign: TextAlign.start,
                                        style: context.typo.h1Bold.copyWith(
                                          fontSize: 19,
                                          height: 1.2,
                                          color: isLight
                                              ? AppColors.primaryDark
                                              : brand.headlineText,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.addTaskSubtitle,
                                        textAlign: TextAlign.start,
                                        style: context.typo.body.copyWith(
                                          fontSize: 13,
                                          color: brand.bodyText,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  tooltip: l10n.close,
                                  style: IconButton.styleFrom(
                                    backgroundColor: isLight
                                        ? const Color(0xFFF3F6F4)
                                        : context.colors
                                            .surfaceContainerHighest,
                                    foregroundColor: brand.bodyText,
                                  ),
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Scrollable form matching AddTaskPage fields
                            Flexible(
                              child: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    if (isLimitReached) ...<Widget>[
                                      _PendingLimitBanner(
                                        message: l10n.pendingTaskLimitReached,
                                      ),
                                      const SizedBox(height: 16),
                                    ],
                                    AbsorbPointer(
                                      absorbing: isLimitReached || _isSaving,
                                      child: Opacity(
                                        opacity: isLimitReached ? 0.5 : 1.0,
                                        child: TaskFormBody(
                                          titleController: _titleController,
                                          notesController: _notesController,
                                          linkController: _linkController,
                                          selectedCategoryId:
                                              _selectedCategoryId,
                                          selectedPriority: _selectedPriority,
                                          selectedDurationMinutes:
                                              _selectedDurationMinutes,
                                          selectedRepeatInterval:
                                              _selectedRepeatInterval,
                                          onCategorySelected: (String id) =>
                                              setState(
                                            () => _selectedCategoryId = id,
                                          ),
                                          onPrioritySelected:
                                              (TaskPriority priority) =>
                                                  setState(
                                            () => _selectedPriority = priority,
                                          ),
                                          onDurationSelected: (int? minutes) =>
                                              setState(
                                            () => _selectedDurationMinutes =
                                                minutes,
                                          ),
                                          onRepeatIntervalSelected:
                                              (RepeatInterval value) =>
                                                  setState(
                                            () => _selectedRepeatInterval =
                                                value,
                                          ),
                                          titleValidator: (String? value) {
                                            if (value == null ||
                                                value.trim().isEmpty) {
                                              return l10n
                                                  .taskTitleRequiredError;
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Primary action button
                            WsidButton(
                              onPressed: (isLimitReached ||
                                      _isSaving ||
                                      _selectedCategoryId == null)
                                  ? null
                                  : () => _submit(
                                        isLimitReached: isLimitReached,
                                      ),
                              label: l10n.addTaskButton,
                              isLoading: _isSaving,
                              isExpanded: true,
                              size: WsidButtonSize.large,
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PendingLimitBanner extends StatelessWidget {
  const _PendingLimitBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final bool isLight = context.isLightTheme;

    return Container(
      key: const ValueKey<String>('pending-limit-banner'),
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: isLight
            ? const Color(0xFFFFF8E6)
            : AppColors.accent.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.65),
          width: 1.2,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(
            Icons.lightbulb_outline_rounded,
            size: 20,
            color: Color(0xFFB7791F),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              textAlign: TextAlign.start,
              style: context.typo.body.copyWith(
                fontSize: 13,
                height: 1.35,
                color: isLight
                    ? const Color(0xFF744210)
                    : const Color(0xFFFDE68A),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
