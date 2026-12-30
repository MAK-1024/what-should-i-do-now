import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/presentation/cubit/journal_cubit.dart';
import 'package:wsidappp/features/journal/presentation/cubit/journal_state.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_cubit.dart';
import 'package:wsidappp/features/journal/presentation/utils/journal_image_share.dart';
import 'package:wsidappp/features/journal/presentation/widgets/freeform_notebook_view.dart';
import 'package:wsidappp/features/journal/presentation/widgets/journal_share_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/mascot_state_view.dart';
import 'package:wsidappp/shared/widgets/shimmer/wsid_shimmer.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Daily Journal (دفتر اليوميات) screen with Quick Daily reflection mode
/// and Freeform Notebook (دفتر حر) mode with 3D page-flip animation.
class JournalScreen extends StatelessWidget {
  const JournalScreen({super.key, this.cubit, this.notebookCubit});

  final JournalCubit? cubit;
  final NotebookCubit? notebookCubit;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        if (cubit != null)
          BlocProvider<JournalCubit>.value(value: cubit!)
        else
          BlocProvider<JournalCubit>(
            create: (_) => getIt<JournalCubit>()..loadEntries(),
          ),
        if (notebookCubit != null)
          BlocProvider<NotebookCubit>.value(value: notebookCubit!)
        else
          BlocProvider<NotebookCubit>(
            create: (_) => getIt<NotebookCubit>()..loadPages(),
          ),
      ],
      child: const _JournalView(),
    );
  }
}

class _JournalView extends StatefulWidget {
  const _JournalView();

  @override
  State<_JournalView> createState() => _JournalViewState();
}

enum _JournalMode { quickDaily, notebook }

class _JournalViewState extends State<_JournalView> {
  final GlobalKey _shareBoundaryKey = GlobalKey();
  bool _isSharingImage = false;
  _JournalMode _mode = _JournalMode.quickDaily;

  Future<void> _openEditor(
    BuildContext context, {
    required DateTime date,
    JournalEntry? existing,
  }) async {
    final JournalCubit cubit = context.read<JournalCubit>();
    final l10n = context.l10n;
    final bool? saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JournalEditorSheet(
        cubit: cubit,
        date: date,
        existing: existing,
      ),
    );
    if (saved == true && context.mounted) {
      WsidSnackBar.showSuccess(context, l10n.entrySavedSuccess);
    }
  }

  Future<void> _pickCalendarDate(
    BuildContext context,
    DateTime current,
  ) async {
    final DateTime today = JournalEntry.normalizeDay(DateTime.now());
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: current.isAfter(today) ? today : current,
      firstDate: DateTime(2024),
      lastDate: today,
    );
    if (picked != null && context.mounted) {
      context.read<JournalCubit>().selectDate(picked);
    }
  }

  Future<void> _shareAsImage(BuildContext context, JournalEntry entry) async {
    if (_isSharingImage) return;
    setState(() => _isSharingImage = true);
    try {
      final RenderRepaintBoundary? boundary = _shareBoundaryKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Journal card is not ready to capture.');
      }
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode journal image.');
      }
      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final String dateTag = JournalEntry.formatDateOnly(entry.entryDate);
      await shareJournalPngBytes(
        pngBytes,
        fileName: 'daoob_journal_$dateTag.png',
        shareText: "Da'oob • دَؤوب ($dateTag)",
      );
    } catch (e) {
      if (context.mounted) {
        WsidSnackBar.showError(context, context.l10n.somethingWentWrong);
      }
    } finally {
      if (mounted) setState(() => _isSharingImage = false);
    }
  }

  Future<void> _shareAsText(BuildContext context, JournalEntry entry) async {
    final l10n = context.l10n;
    final String dateStr = DateFormat.yMMMd('en').format(entry.entryDate);
    final StringBuffer buffer = StringBuffer()
      ..writeln("📓 ${l10n.dailyJournal} — $dateStr")
      ..writeln()
      ..writeln("🎯 ${l10n.journalDidWellPrompt}")
      ..writeln(entry.didWell.isEmpty ? '—' : entry.didWell)
      ..writeln()
      ..writeln("⚠️ ${l10n.journalFailedBecausePrompt}")
      ..writeln(entry.failedBecause.isEmpty ? '—' : entry.failedBecause)
      ..writeln()
      ..writeln("🌱 ${l10n.journalFixTomorrowPrompt}")
      ..writeln(entry.fixTomorrow.isEmpty ? '—' : entry.fixTomorrow)
      ..writeln()
      ..write("— ${l10n.journalSharedFrom}");

    try {
      await SharePlus.instance.share(
        ShareParams(text: buffer.toString()),
      );
    } catch (_) {
      if (context.mounted) {
        WsidSnackBar.showError(context, l10n.somethingWentWrong);
      }
    }
  }

  Future<void> _confirmDelete(BuildContext context, JournalEntry entry) async {
    final l10n = context.l10n;
    final bool confirmed = await WsidConfirmationDialog.show(
      context,
      title: l10n.delete,
      message: l10n.deleteEntryConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final bool ok = await context.read<JournalCubit>().deleteEntry(entry.id);
    if (ok && context.mounted) {
      WsidSnackBar.showSuccess(context, l10n.entryDeletedSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.dailyJournal),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
            children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
            child: SegmentedButton<_JournalMode>(
              key: const ValueKey<String>('journal-mode-switcher'),
              showSelectedIcon: false,
              segments: <ButtonSegment<_JournalMode>>[
                ButtonSegment<_JournalMode>(
                  value: _JournalMode.quickDaily,
                  icon: const Icon(Icons.today_rounded, size: 18),
                  label: Text(l10n.journalModeQuickDaily),
                ),
                ButtonSegment<_JournalMode>(
                  value: _JournalMode.notebook,
                  icon: const Icon(Icons.menu_book_rounded, size: 18),
                  label: Text(l10n.journalModeNotebook),
                ),
              ],
              selected: <_JournalMode>{_mode},
              onSelectionChanged: (Set<_JournalMode> selection) {
                if (selection.isEmpty) return;
                setState(() => _mode = selection.first);
              },
            ),
          ),
          Expanded(
            child: _mode == _JournalMode.notebook
                ? const FreeformNotebookView()
                : BlocConsumer<JournalCubit, JournalState>(
        listenWhen: (_, JournalState current) =>
            current is JournalLoaded && current.actionErrorMessage != null,
        listener: (BuildContext context, JournalState state) {
          if (state is JournalLoaded && state.actionErrorMessage != null) {
            WsidSnackBar.showError(context, state.actionErrorMessage!);
            context.read<JournalCubit>().clearActionError();
          }
        },
        builder: (BuildContext context, JournalState state) {
          return switch (state) {
            JournalInitial() || JournalLoading() =>
              const WsidShimmerPageLoader(),
            JournalUnauthenticated() => MascotStateView.empty(
                title: l10n.signInRequiredJournal,
                subtitle: l10n.signInRequiredJournalSubtitle,
                actionLabel: l10n.logInButton,
                actionIcon: Icons.login_rounded,
                onAction: () => GoRouter.maybeOf(context)?.go(RouteList.auth),
              ),
            JournalError(:final String message) => MascotStateView.error(
                title: l10n.somethingWentWrong,
                subtitle: message,
                actionLabel: l10n.retry,
                onAction: () => context.read<JournalCubit>().loadEntries(),
              ),
            JournalLoaded(
              :final List<JournalEntry> entries,
              :final DateTime selectedDate,
              :final bool isSaving,
            ) =>
              () {
                final JournalEntry? currentEntry = state.selectedEntry;
                final DateTime today = JournalEntry.normalizeDay(DateTime.now());
                final List<DateTime> stripDates = <DateTime>[
                  today,
                  for (final JournalEntry e in entries)
                    if (e.entryDate != today) e.entryDate,
                ];
                if (!stripDates.contains(selectedDate)) {
                  stripDates.insert(1, selectedDate);
                }

                return RefreshIndicator(
                  onRefresh: () => context.read<JournalCubit>().loadEntries(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    children: <Widget>[
                      // Date / Past Entries strip
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: <Widget>[
                                  for (final DateTime d in stripDates) ...<Widget>[
                                    ChoiceChip(
                                      label: Text(
                                        d == today
                                            ? '${DateFormat.MMMd('en').format(d)} ★'
                                            : DateFormat.MMMd('en').format(d),
                                      ),
                                      selected: d == selectedDate,
                                      onSelected: (_) => context
                                          .read<JournalCubit>()
                                          .selectDate(d),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          IconButton(
                            key: const ValueKey<String>(
                              'journal-calendar-picker-btn',
                            ),
                            tooltip: l10n.pastEntries,
                            onPressed: () =>
                                _pickCalendarDate(context, selectedDate),
                            icon: Icon(
                              Icons.calendar_month_outlined,
                              color: brand.primaryAction,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (currentEntry == null)
                        MascotStateView.empty(
                          title: l10n.noJournalEntryYet,
                          subtitle: l10n.noJournalEntrySubtitle,
                          actionLabel: l10n.writeTodaysEntry,
                          actionIcon: Icons.edit_note_rounded,
                          onAction: isSaving
                              ? null
                              : () => _openEditor(
                                    context,
                                    date: selectedDate,
                                  ),
                        )
                      else ...<Widget>[
                        RepaintBoundary(
                          key: _shareBoundaryKey,
                          child: JournalShareCard(entry: currentEntry),
                        ),
                        const SizedBox(height: 20),

                        // Share as Image + Share as Text
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: WsidButton(
                                key: const ValueKey<String>(
                                  'journal-share-image-btn',
                                ),
                                onPressed: _isSharingImage
                                    ? null
                                    : () => _shareAsImage(context, currentEntry),
                                isLoading: _isSharingImage,
                                label: l10n.shareAsImage,
                                icon: Icons.image_outlined,
                                variant: WsidButtonVariant.primary,
                                size: WsidButtonSize.medium,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: WsidButton(
                                key: const ValueKey<String>(
                                  'journal-share-text-btn',
                                ),
                                onPressed: () =>
                                    _shareAsText(context, currentEntry),
                                label: l10n.shareAsText,
                                icon: Icons.share_outlined,
                                variant: WsidButtonVariant.outlined,
                                size: WsidButtonSize.medium,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Edit + Delete row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            TextButton.icon(
                              onPressed: isSaving
                                  ? null
                                  : () => _openEditor(
                                        context,
                                        date: selectedDate,
                                        existing: currentEntry,
                                      ),
                              icon: const Icon(Icons.edit_outlined, size: 18),
                              label: Text(l10n.editEntry),
                            ),
                            const SizedBox(width: 16),
                            TextButton.icon(
                              onPressed: isSaving
                                  ? null
                                  : () => _confirmDelete(context, currentEntry),
                              icon: const Icon(Icons.delete_outline, size: 18),
                              label: Text(l10n.delete),
                              style: TextButton.styleFrom(
                                foregroundColor: brand.destructiveText,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                );
              }(),
          };
        },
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

class _JournalEditorSheet extends StatefulWidget {
  const _JournalEditorSheet({
    required this.cubit,
    required this.date,
    this.existing,
  });

  final JournalCubit cubit;
  final DateTime date;
  final JournalEntry? existing;

  @override
  State<_JournalEditorSheet> createState() => _JournalEditorSheetState();
}

class _JournalEditorSheetState extends State<_JournalEditorSheet> {
  late final TextEditingController _didWellController =
      TextEditingController(text: widget.existing?.didWell ?? '');
  late final TextEditingController _failedController =
      TextEditingController(text: widget.existing?.failedBecause ?? '');
  late final TextEditingController _fixController =
      TextEditingController(text: widget.existing?.fixTomorrow ?? '');
  bool _isSaving = false;

  @override
  void dispose() {
    _didWellController.dispose();
    _failedController.dispose();
    _fixController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (_didWellController.text.trim().isEmpty &&
        _failedController.text.trim().isEmpty &&
        _fixController.text.trim().isEmpty) {
      WsidSnackBar.showInfo(context, l10n.journalEmptyFieldError);
      return;
    }

    setState(() => _isSaving = true);
    final bool ok = await widget.cubit.saveEntry(
      date: widget.date,
      didWell: _didWellController.text,
      failedBecause: _failedController.text,
      fixTomorrow: _fixController.text,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (ok) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isLight = context.isLightTheme;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        decoration: BoxDecoration(
          color: isLight ? Colors.white : context.colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                '${l10n.dailyJournal} • ${DateFormat.yMMMd('en').format(widget.date)}',
                style: context.typo.h3Bold.copyWith(color: brand.headlineText),
              ),
              const SizedBox(height: 16),
              WsidTextField(
                controller: _didWellController,
                label: l10n.journalDidWellPrompt,
                hintText: l10n.journalDidWellHint,
                prefixIcon: Icons.track_changes_rounded,
                isRequired: false,
                isTextArea: true,
              ),
              const SizedBox(height: 14),
              WsidTextField(
                controller: _failedController,
                label: l10n.journalFailedBecausePrompt,
                hintText: l10n.journalFailedBecauseHint,
                prefixIcon: Icons.warning_amber_rounded,
                isRequired: false,
                isTextArea: true,
              ),
              const SizedBox(height: 14),
              WsidTextField(
                controller: _fixController,
                label: l10n.journalFixTomorrowPrompt,
                hintText: l10n.journalFixTomorrowHint,
                prefixIcon: Icons.eco_outlined,
                isRequired: false,
                isTextArea: true,
              ),
              const SizedBox(height: 20),
              WsidButton(
                key: const ValueKey<String>('journal-save-btn'),
                onPressed: _isSaving ? null : _save,
                isLoading: _isSaving,
                label: l10n.saveEntry,
                isExpanded: true,
                size: WsidButtonSize.large,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
