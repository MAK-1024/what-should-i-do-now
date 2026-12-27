import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/task_duration_presets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/categories/domain/entities/category.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_cubit.dart';
import 'package:wsidappp/features/categories/presentation/cubit/category_state.dart';
import 'package:wsidappp/features/categories/presentation/pages/add_category_page.dart';
import 'package:wsidappp/features/tasks/domain/entities/task.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_selection_chip.dart';
import 'package:wsidappp/features/tasks/presentation/widgets/tasks_page_widgets/shared/task_status_badge.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Shared add/edit task form (`333:1834`, `446:3056`).
class TaskFormBody extends StatelessWidget {
  const TaskFormBody({
    super.key,
    required this.titleController,
    required this.notesController,
    required this.linkController,
    required this.selectedCategoryId,
    required this.selectedPriority,
    required this.selectedDurationMinutes,
    required this.onCategorySelected,
    required this.onPrioritySelected,
    required this.onDurationSelected,
    this.selectedRepeatInterval = RepeatInterval.none,
    this.onRepeatIntervalSelected,
    this.selectedRepeatStartAt,
    this.onRepeatStartAtChanged,
    this.showLinkClear = false,
    this.onLinkClear,
    this.titleValidator,
  });

  final TextEditingController titleController;
  final TextEditingController notesController;
  final TextEditingController linkController;
  final String? selectedCategoryId;
  final TaskPriority? selectedPriority;
  final int? selectedDurationMinutes;
  final RepeatInterval? selectedRepeatInterval;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<TaskPriority> onPrioritySelected;
  final ValueChanged<int?> onDurationSelected;
  final ValueChanged<RepeatInterval>? onRepeatIntervalSelected;
  final DateTime? selectedRepeatStartAt;
  final ValueChanged<DateTime?>? onRepeatStartAtChanged;
  final bool showLinkClear;
  final VoidCallback? onLinkClear;
  final String? Function(String?)? titleValidator;

  Future<void> _openCustomDuration(BuildContext context) async {
    final int? value = await showDialog<int>(
      context: context,
      builder: (_) => const _CustomDurationDialog(),
    );
    if (value != null) onDurationSelected(value);
  }

  void _openAddCategory(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<CategoryCubit>.value(
          value: context.read<CategoryCubit>(),
          child: const AddCategoryPage(),
        ),
      ),
    );
  }

  Future<void> _pickRepeatDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime current = (selectedRepeatStartAt ?? now).toLocal();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: current.isBefore(DateTime(now.year, now.month, now.day))
          ? now
          : current,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (pickedDate == null) return;
    onRepeatStartAtChanged?.call(
      DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        current.hour,
        current.minute,
      ),
    );
  }

  Future<void> _pickRepeatTime(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime current = (selectedRepeatStartAt ?? now).toLocal();
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (pickedTime == null) return;
    onRepeatStartAtChanged?.call(
      DateTime(
        current.year,
        current.month,
        current.day,
        pickedTime.hour,
        pickedTime.minute,
      ),
    );
  }

  String _durationLabel(AppLocalizations l10n, int minutes) =>
      minutes == 60 ? l10n.durationOneHour : l10n.durationPreset(minutes);

  String _repeatLabel(AppLocalizations l10n, RepeatInterval interval) =>
      switch (interval) {
        RepeatInterval.none => l10n.repeatNone,
        RepeatInterval.daily => l10n.repeatDaily,
        RepeatInterval.weekly => l10n.repeatWeekly,
        RepeatInterval.monthly => l10n.repeatMonthly,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<CategoryCubit, CategoryState>(
      builder: (BuildContext context, CategoryState categoryState) {
        final List<Category> categories = categoryState.maybeWhen(
          loaded: (List<Category> items, _) => items,
          orElse: () => const <Category>[],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _TaskNameField(
              controller: titleController,
              label: l10n.taskNameLabel,
              hintText: l10n.taskNamePlaceholder,
              helperText: l10n.keepItShort,
              validator: titleValidator,
            ),
            const SizedBox(height: 32),
            _NotesField(
              controller: notesController,
              label: l10n.notesSection,
              hintText: l10n.notesPlaceholder,
            ),
            const SizedBox(height: 32),
            _LinkField(
              controller: linkController,
              label: l10n.linkSection,
              hintText: l10n.pasteLinkPlaceholder,
              showClear: showLinkClear,
              onClear: onLinkClear,
            ),
            const SizedBox(height: 16),
            _ChipSection(
              title: l10n.category,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final Category category in categories)
                    TaskSelectionChip(
                      label: category.name,
                      selected: category.id == selectedCategoryId,
                      onTap: () => onCategorySelected(category.id),
                    ),
                  TaskSelectionChip.add(onTap: () => _openAddCategory(context)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _ChipSection(
              title: l10n.priority,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: TaskPriority.values.map((TaskPriority priority) {
                  return TaskSelectionChip(
                    label: priority.chipLabel(l10n),
                    selected: priority == selectedPriority,
                    onTap: () => onPrioritySelected(priority),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            _ChipSection(
              title: l10n.timeNeeded,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final int minutes in TaskDurationPresets.minutes)
                    TaskSelectionChip(
                      label: _durationLabel(l10n, minutes),
                      selected: selectedDurationMinutes == minutes,
                      onTap: () => onDurationSelected(
                        selectedDurationMinutes == minutes ? null : minutes,
                      ),
                    ),
                  if (selectedDurationMinutes != null &&
                      !TaskDurationPresets.minutes
                          .contains(selectedDurationMinutes))
                    TaskSelectionChip(
                      label: _durationLabel(l10n, selectedDurationMinutes!),
                      selected: true,
                      onTap: () => onDurationSelected(null),
                    ),
                  TaskSelectionChip.add(
                    onTap: () => _openCustomDuration(context),
                  ),
                ],
              ),
            ),
            if (onRepeatIntervalSelected != null) ...<Widget>[
              const SizedBox(height: 16),
              _ChipSection(
                title: l10n.repeat,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: RepeatInterval.values.map((RepeatInterval interval) {
                    return TaskSelectionChip(
                      label: _repeatLabel(l10n, interval),
                      selected: interval == selectedRepeatInterval,
                      onTap: () {
                        onRepeatIntervalSelected!(interval);
                        if (interval == RepeatInterval.none) {
                          onRepeatStartAtChanged?.call(null);
                        }
                      },
                    );
                  }).toList(growable: false),
                ),
              ),
              if (selectedRepeatInterval != null &&
                  selectedRepeatInterval != RepeatInterval.none &&
                  onRepeatStartAtChanged != null) ...<Widget>[
                const SizedBox(height: 16),
                _ChipSection(
                  title: l10n.repeatStartDateTime,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      TaskSelectionChip(
                        key: const ValueKey<String>('repeat-date-chip'),
                        label: selectedRepeatStartAt != null
                            ? DateFormat.yMMMd().format(
                                selectedRepeatStartAt!.toLocal(),
                              )
                            : l10n.pickDate,
                        selected: selectedRepeatStartAt != null,
                        onTap: () => _pickRepeatDate(context),
                      ),
                      TaskSelectionChip(
                        key: const ValueKey<String>('repeat-time-chip'),
                        label: selectedRepeatStartAt != null
                            ? DateFormat.jm().format(
                                selectedRepeatStartAt!.toLocal(),
                              )
                            : l10n.pickTime,
                        selected: selectedRepeatStartAt != null,
                        onTap: () => _pickRepeatTime(context),
                      ),
                      if (selectedRepeatStartAt != null)
                        TaskSelectionChip(
                          key: const ValueKey<String>('repeat-datetime-clear'),
                          label: l10n.clearSearch,
                          selected: false,
                          onTap: () => onRepeatStartAtChanged!(null),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}

class _CustomDurationDialog extends StatefulWidget {
  const _CustomDurationDialog();

  @override
  State<_CustomDurationDialog> createState() => _CustomDurationDialogState();
}

class _CustomDurationDialogState extends State<_CustomDurationDialog> {
  final TextEditingController _minutesController = TextEditingController();

  @override
  void dispose() {
    _minutesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: context.radius.lg),
      title: Text(l10n.customDurationTitle),
      content: TextField(
        controller: _minutesController,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(hintText: l10n.customDurationHint),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final int? parsed = int.tryParse(_minutesController.text.trim());
            if (parsed == null || parsed <= 0) return;
            Navigator.of(context).pop(parsed);
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _ChipSection extends StatelessWidget {
  const _ChipSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: context.typo.bodyBold.copyWith(
            color: context.brand.sectionLabel,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _NotesField extends StatelessWidget {
  const _NotesField({
    required this.controller,
    required this.label,
    required this.hintText,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return WsidTextField(
      controller: controller,
      label: label,
      hintText: hintText,
      prefixIcon: Icons.notes_outlined,
      prefixIconColor: context.brand.fieldLabel,
      isRequired: false,
      isTextArea: true,
    );
  }
}

class _TaskNameField extends StatelessWidget {
  const _TaskNameField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.helperText,
    this.validator,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final String helperText;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        WsidTextField(
          controller: controller,
          label: label,
          hintText: hintText,
          prefixIcon: Icons.edit_outlined,
          prefixIconColor: brand.fieldLabel,
          textInputAction: TextInputAction.next,
          validator: validator,
        ),
        const SizedBox(height: 6),
        Text(
          helperText,
          style: context.typo.caption.copyWith(color: brand.captionMuted),
        ),
      ],
    );
  }
}

class _LinkField extends StatelessWidget {
  const _LinkField({
    required this.controller,
    required this.label,
    required this.hintText,
    required this.showClear,
    this.onClear,
  });

  final TextEditingController controller;
  final String label;
  final String hintText;
  final bool showClear;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return WsidTextField(
      controller: controller,
      label: label,
      hintText: hintText,
      prefixIcon: Icons.link,
      prefixIconColor: brand.fieldLabel,
      keyboardType: TextInputType.url,
      isRequired: false,
      suffixIcon: showClear
          ? IconButton(
              icon: Icon(Icons.close, color: brand.iconMuted),
              onPressed: onClear,
            )
          : null,
    );
  }
}
