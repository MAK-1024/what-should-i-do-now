import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:share_plus/share_plus.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_cubit.dart';
import 'package:wsidappp/features/journal/presentation/cubit/notebook_state.dart';
import 'package:wsidappp/features/journal/presentation/utils/journal_image_share.dart';
import 'package:wsidappp/features/journal/presentation/widgets/notebook_page_share_card.dart';
import 'package:wsidappp/features/journal/presentation/widgets/notebook_painters.dart';
import 'package:wsidappp/shared/widgets/mascot_state_view.dart';
import 'package:wsidappp/shared/widgets/shimmer/wsid_shimmer.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';

/// Freeform Notebook (دفتر / كراسة) with ruled pages, 3D page-flip physics,
/// debounced auto-save, "+ New Page", and image/text sharing.
class FreeformNotebookView extends StatefulWidget {
  const FreeformNotebookView({super.key});

  @override
  State<FreeformNotebookView> createState() => _FreeformNotebookViewState();
}

class _FreeformNotebookViewState extends State<FreeformNotebookView> {
  late final PageController _pageController = PageController(
    viewportFraction: 0.96,
  );
  final GlobalKey _shareBoundaryKey = GlobalKey();
  bool _isSharingImage = false;
  NotebookPage? _shareTargetPage;
  int _shareTargetTotal = 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _createNewPage(BuildContext context) async {
    final NotebookCubit cubit = context.read<NotebookCubit>();
    FocusScope.of(context).unfocus();
    final int? newIndex = await cubit.createNewPage();
    if (newIndex != null && mounted && _pageController.hasClients) {
      await _pageController.animateToPage(
        newIndex,
        duration: const Duration(milliseconds: 480),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    NotebookPage page,
  ) async {
    final l10n = context.l10n;
    final NotebookCubit cubit = context.read<NotebookCubit>();
    final bool confirmed = await WsidConfirmationDialog.show(
      context,
      title: l10n.delete,
      message: l10n.notebookDeletePageConfirm,
      confirmLabel: l10n.delete,
      cancelLabel: l10n.cancel,
      isDestructive: true,
    );
    if (confirmed) {
      final bool ok = await cubit.deletePage(page.id);
      if (ok && context.mounted) {
        WsidSnackBar.showInfo(context, l10n.notebookPageDeleted);
      }
    }
  }

  Future<void> _shareAsImage(
    BuildContext context,
    NotebookPage page,
    int totalPages,
  ) async {
    if (_isSharingImage) return;
    setState(() {
      _isSharingImage = true;
      _shareTargetPage = page;
      _shareTargetTotal = totalPages;
    });

    try {
      // Wait one frame so the offstage RepaintBoundary renders with latest text.
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
      final RenderRepaintBoundary? boundary = _shareBoundaryKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw StateError('Notebook page card is not ready to capture.');
      }
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Could not encode notebook page image.');
      }
      final Uint8List pngBytes = byteData.buffer.asUint8List();
      await shareJournalPngBytes(
        pngBytes,
        fileName: 'daoob_notebook_page_${page.pageNumber}.png',
        shareText: page.title.trim().isNotEmpty
            ? "${page.title.trim()} — Da'oob • دَؤوب"
            : "Da'oob • دَؤوب",
      );
    } catch (_) {
      if (context.mounted) {
        WsidSnackBar.showError(context, context.l10n.somethingWentWrong);
      }
    } finally {
      if (mounted) {
        setState(() => _isSharingImage = false);
      }
    }
  }

  Future<void> _shareAsText(
    BuildContext context,
    NotebookPage page,
    int totalPages,
  ) async {
    final l10n = context.l10n;
    final String dateStr = DateFormat.yMMMd('en').format(page.createdAt);
    final StringBuffer buffer = StringBuffer()
      ..writeln(
        '📓 ${page.title.trim().isNotEmpty ? page.title.trim() : l10n.journalModeNotebook} — $dateStr',
      )
      ..writeln('${l10n.notebookPageWord} ${page.pageNumber} / $totalPages')
      ..writeln()
      ..writeln(page.content.trim().isEmpty ? '—' : page.content.trim())
      ..writeln()
      ..write('— ${l10n.journalSharedFrom}');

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

  Future<void> _openShareOptions(
    BuildContext context,
    NotebookPage page,
    int totalPages,
  ) async {
    final l10n = context.l10n;
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.image_outlined),
                  title: Text(l10n.shareAsImage),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _shareAsImage(context, page, totalPages);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.share_outlined),
                  title: Text(l10n.shareAsText),
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _shareAsText(context, page, totalPages);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return BlocConsumer<NotebookCubit, NotebookState>(
      listener: (BuildContext context, NotebookState state) {
        if (state is NotebookLoaded && state.actionErrorMessage != null) {
          WsidSnackBar.showError(context, state.actionErrorMessage!);
        }
      },
      builder: (BuildContext context, NotebookState state) {
        return switch (state) {
          NotebookInitial() || NotebookLoading() => const Padding(
              padding: EdgeInsets.all(20),
              child: WsidShimmerPageLoader(),
            ),
          NotebookUnauthenticated() => Padding(
              padding: const EdgeInsets.all(24),
              child: MascotStateView.empty(
                title: l10n.signInRequiredJournal,
                subtitle: l10n.signInRequiredJournalSubtitle,
                actionLabel: l10n.logInButton,
                actionIcon: Icons.login_rounded,
                onAction: () => GoRouter.maybeOf(context)?.go(RouteList.auth),
              ),
            ),
          NotebookError(:final String message) => Padding(
              padding: const EdgeInsets.all(24),
              child: MascotStateView.error(
                title: l10n.somethingWentWrong,
                subtitle: message,
                actionLabel: l10n.retry,
                onAction: () => context.read<NotebookCubit>().loadPages(),
              ),
            ),
          NotebookLoaded(
            :final List<NotebookPage> pages,
            :final bool isSaving,
            :final bool isCreating,
          ) =>
            pages.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: MascotStateView.empty(
                        title: l10n.notebookEmptyTitle,
                        subtitle: l10n.notebookEmptySubtitle,
                        actionLabel: l10n.notebookCreateFirstPage,
                        actionIcon: Icons.note_add_outlined,
                        onAction: isCreating
                            ? null
                            : () => _createNewPage(context),
                      ),
                    ),
                  )
                : Stack(
                    children: <Widget>[
                      // Offstage RepaintBoundary for crisp PNG export of the active page
                      if (_shareTargetPage != null)
                        Positioned(
                          left: -9999,
                          top: -9999,
                          child: SizedBox(
                            width: 390,
                            child: RepaintBoundary(
                              key: _shareBoundaryKey,
                              child: NotebookPageShareCard(
                                page: _shareTargetPage!,
                                totalPages: _shareTargetTotal,
                              ),
                            ),
                          ),
                        ),

                      Column(
                        children: <Widget>[
                          Expanded(
                            child: ScrollConfiguration(
                              behavior:
                                  ScrollConfiguration.of(context).copyWith(
                                dragDevices: const <ui.PointerDeviceKind>{
                                  ui.PointerDeviceKind.touch,
                                  ui.PointerDeviceKind.mouse,
                                  ui.PointerDeviceKind.trackpad,
                                },
                              ),
                              child: PageView.builder(
                              key: const ValueKey<String>(
                                'notebook-page-view',
                              ),
                              controller: _pageController,
                              itemCount: pages.length,
                              physics: const BouncingScrollPhysics(),
                              onPageChanged: (int index) {
                                FocusScope.of(context).unfocus();
                                context
                                    .read<NotebookCubit>()
                                    .setCurrentIndex(index);
                              },
                              itemBuilder: (BuildContext context, int index) {
                                final NotebookPage page = pages[index];
                                return AnimatedBuilder(
                                  animation: _pageController,
                                  builder: (
                                    BuildContext context,
                                    Widget? child,
                                  ) {
                                    double currentPage = index.toDouble();
                                    if (_pageController.hasClients &&
                                        _pageController
                                            .position.haveDimensions) {
                                      currentPage =
                                          _pageController.page ??
                                              index.toDouble();
                                    }
                                    final double delta = currentPage - index;
                                    final double clampedDelta =
                                        delta.clamp(-1.0, 1.0);
                                    // Respect RTL direction so Arabic notebooks flip right-to-left
                                    final double dirSign = isRtl ? -1.0 : 1.0;
                                    final double angle =
                                        clampedDelta * (math.pi * 0.42) * dirSign;
                                    final Alignment pivot = (clampedDelta >= 0)
                                        ? (isRtl
                                            ? Alignment.centerRight
                                            : Alignment.centerLeft)
                                        : (isRtl
                                            ? Alignment.centerLeft
                                            : Alignment.centerRight);
                                    final double shadowAlpha = (clampedDelta
                                                .abs() *
                                            NotebookPaperTheme.of(context)
                                                .flipShadowMaxAlpha)
                                        .clamp(0.0, 0.30);

                                    final Matrix4 transform =
                                        Matrix4.identity()
                                          ..setEntry(3, 2, 0.001)
                                          ..rotateY(angle);

                                    return Transform(
                                      transform: transform,
                                      alignment: pivot,
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: <Widget>[
                                          child!,
                                          if (shadowAlpha > 0.01)
                                            IgnorePointer(
                                              child: Container(
                                                margin:
                                                    const EdgeInsets.fromLTRB(
                                                  6,
                                                  16,
                                                  6,
                                                  12,
                                                ),
                                                decoration: BoxDecoration(
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                  color: context.colors.shadow
                                                      .withValues(
                                                    alpha: shadowAlpha,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                  child: _NotebookRuledPage(
                                    key: ValueKey<String>(page.id),
                                    page: page,
                                    totalPages: pages.length,
                                    isSaving: isSaving,
                                    onSave: (String title, String content) =>
                                        context.read<NotebookCubit>().savePage(
                                              id: page.id,
                                              title: title,
                                              content: content,
                                            ),
                                    onShare: () => _openShareOptions(
                                      context,
                                      page,
                                      pages.length,
                                    ),
                                    onDelete: () =>
                                        _confirmDelete(context, page),
                                  ),
                                );
                              },
                            ),
                            ),
                          ),
                          const SizedBox(height: 64),
                        ],
                      ),

                      PositionedDirectional(
                        bottom: 14,
                        end: 16,
                        child: SafeArea(
                          top: false,
                          child: FloatingActionButton.extended(
                            key: const ValueKey<String>('notebook-new-page-fab'),
                            onPressed: isCreating
                                ? null
                                : () => _createNewPage(context),
                            backgroundColor: brand.primaryAction,
                            foregroundColor: context.colors.onPrimary,
                            icon: isCreating
                                ? SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: context.colors.onPrimary,
                                    ),
                                  )
                                : const Icon(Icons.add_rounded),
                            label: Text(l10n.notebookNewPage),
                          ),
                        ),
                      ),
                    ],
                  ),
        };
      },
    );
  }
}

class _NotebookRuledPage extends StatefulWidget {
  const _NotebookRuledPage({
    super.key,
    required this.page,
    required this.totalPages,
    required this.isSaving,
    required this.onSave,
    required this.onShare,
    required this.onDelete,
  });

  final NotebookPage page;
  final int totalPages;
  final bool isSaving;
  final Future<bool> Function(String title, String content) onSave;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  State<_NotebookRuledPage> createState() => _NotebookRuledPageState();
}

class _NotebookRuledPageState extends State<_NotebookRuledPage> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.page.title,
  );
  late final TextEditingController _contentController = TextEditingController(
    text: widget.page.content,
  );
  Timer? _debounce;
  bool _dirty = false;

  @override
  void didUpdateWidget(covariant _NotebookRuledPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirty && oldWidget.page.id == widget.page.id) {
      if (_titleController.text != widget.page.title) {
        _titleController.text = widget.page.title;
      }
      if (_contentController.text != widget.page.content) {
        _contentController.text = widget.page.content;
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    if (_dirty) {
      // Flush unsaved edits when flipping away or closing.
      widget.onSave(_titleController.text, _contentController.text);
    }
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _onChanged() {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), () {
      _flushSave();
    });
  }

  Future<void> _flushSave() async {
    if (!_dirty) return;
    _dirty = false;
    await widget.onSave(_titleController.text, _contentController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final NotebookPaperTheme paper = NotebookPaperTheme.of(context);
    final String dateStr =
        DateFormat.yMMMd('en').format(widget.page.createdAt);

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: context.colors.shadow.withValues(alpha: 0.16),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: CustomPaint(
                  painter: NotebookPaperPainter(
                    isRtl: isRtl,
                    theme: paper,
                    firstLineOffset: 62,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: paper.paperBorder,
                        width: 1.2,
                      ),
                    ),
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      46,
                      22,
                      16,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        // Top line: optional title + date stamp
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _titleController,
                                cursorColor: context.colors.primary,
                                onChanged: (_) => _onChanged(),
                                style: context.typo.h3Bold.copyWith(
                                  fontSize: 16,
                                  color: paper.ink,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  hintText: l10n.notebookTitleHint,
                                  hintStyle: context.typo.body.copyWith(
                                    fontSize: 15,
                                    color:
                                        paper.inkMuted.withValues(alpha: 0.65),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.isSaving ? l10n.notebookSaving : dateStr,
                              style: context.typo.captionBold.copyWith(
                                fontSize: 11,
                                color: widget.isSaving
                                    ? paper.accent
                                    : paper.inkMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Full-page ruled multiline content editor
                        Expanded(
                          child: TextField(
                            controller: _contentController,
                            cursorColor: context.colors.primary,
                            onChanged: (_) => _onChanged(),
                            maxLines: null,
                            expands: true,
                            textAlignVertical: TextAlignVertical.top,
                            keyboardType: TextInputType.multiline,
                            style: context.typo.body.copyWith(
                              fontSize: 14.5,
                              height: NotebookPaperTheme.lineSpacing / 14.5,
                              color: paper.ink,
                            ),
                            strutStyle: const StrutStyle(
                              fontSize: 14.5,
                              height: NotebookPaperTheme.lineSpacing / 14.5,
                              forceStrutHeight: true,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: l10n.notebookContentHint,
                              hintStyle: context.typo.body.copyWith(
                                fontSize: 14.5,
                                height: NotebookPaperTheme.lineSpacing / 14.5,
                                color: paper.inkMuted.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                        ),

                        // Bottom bar: Share, Delete, and subtle page number badge
                        Container(
                          padding: const EdgeInsets.only(top: 6),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: paper.paperBorder,
                                width: 1,
                              ),
                            ),
                          ),
                          child: Row(
                            children: <Widget>[
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.shareAsImage,
                                onPressed: widget.onShare,
                                icon: Icon(
                                  Icons.share_outlined,
                                  size: 19,
                                  color: paper.accent,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: l10n.delete,
                                onPressed: widget.onDelete,
                                icon: Icon(
                                  Icons.delete_outline,
                                  size: 19,
                                  color: context.brand.destructiveText,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: paper.badgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${l10n.notebookPageWord} ${widget.page.pageNumber} / ${widget.totalPages}',
                                  style: context.typo.captionBold.copyWith(
                                    fontSize: 11.5,
                                    color: paper.badgeText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 18,
              right: 18,
              height: 24,
              child: CustomPaint(painter: SpiralRingsPainter(theme: paper)),
            ),
          ],
        ),
      ),
    );
  }
}
