import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/cubit/task_list_cubit.dart';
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
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _linkController = TextEditingController();

  String? _selectedCategoryId;
  TaskPriority? _selectedPriority;
  int? _selectedDurationMinutes;
  RepeatInterval? _selectedRepeatInterval;
  DateTime? _selectedRepeatStartAt;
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
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  String? _nullIfBlank(String value) {
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final RepeatInterval resolvedRepeat =
        _selectedRepeatInterval ?? RepeatInterval.none;
    final bool ok = await widget.taskListCubit.createTask(
      categoryId: _selectedCategoryId,
      title: _titleController.text.trim(),
      description: _nullIfBlank(_notesController.text),
      priority: _selectedPriority ?? TaskPriority.medium,
      estimatedDuration: _selectedDurationMinutes,
      link: _nullIfBlank(_linkController.text),
      repeatInterval: resolvedRepeat,
      nextDueAt:
          resolvedRepeat == RepeatInterval.none ? null : _selectedRepeatStartAt,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      final l10n = context.l10n;
      Navigator.of(context).pop();
      WsidSnackBar.showSuccess(context, l10n.taskAddedSuccess);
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
              child: BlocBuilder<CategoryCubit, CategoryState>(
                builder: (BuildContext context, CategoryState categoryState) {
                  final List<Category> categories = categoryState.maybeWhen(
                    loaded: (List<Category> cats, _) => cats,
                    orElse: () => const <Category>[],
                  );
                  if (_selectedCategoryId == null && categories.isNotEmpty) {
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
                                    AbsorbPointer(
                                      absorbing: _isSaving,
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
                                          selectedRepeatStartAt:
                                              _selectedRepeatStartAt,
                                          onCategorySelected: (String id) =>
                                              setState(
                                            () => _selectedCategoryId =
                                                _selectedCategoryId == id
                                                    ? null
                                                    : id,
                                          ),
                                          onPrioritySelected:
                                              (TaskPriority priority) =>
                                                  setState(
                                            () => _selectedPriority =
                                                _selectedPriority == priority
                                                    ? null
                                                    : priority,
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
                                                _selectedRepeatInterval == value
                                                    ? null
                                                    : value,
                                          ),
                                          onRepeatStartAtChanged:
                                              (DateTime? value) => setState(
                                            () => _selectedRepeatStartAt =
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
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Primary action button
                            WsidButton(
                              onPressed:
                                  (_isSaving || _selectedCategoryId == null)
                                      ? null
                                      : _submit,
                              label: l10n.addTaskButton,
                              isLoading: _isSaving,
                              isExpanded: true,
                              size: WsidButtonSize.large,
                            ),
                          ],
                        ),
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
