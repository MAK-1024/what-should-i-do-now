import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/notebook_page.dart';
import 'package:wsidappp/features/journal/presentation/widgets/notebook_painters.dart';

/// Non-interactive spiral-bound card used to export a [NotebookPage] as PNG.
class NotebookPageShareCard extends StatelessWidget {
  const NotebookPageShareCard({
    super.key,
    required this.page,
    required this.totalPages,
    this.paperTheme,
  });

  final NotebookPage page;
  final int totalPages;
  final NotebookPaperTheme? paperTheme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final NotebookPaperTheme paper =
        paperTheme ?? NotebookPaperTheme.of(context);
    final String formattedDate = DateFormat.yMMMd('en').format(page.createdAt);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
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
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: paper.paperBorder,
                      width: 1.2,
                    ),
                  ),
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    48,
                    26,
                    20,
                    18,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.asset(
                              AppAssets.appIcon,
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  page.title.trim().isNotEmpty
                                      ? page.title.trim()
                                      : "Da'oob • دَؤوب",
                                  style: context.typo.h3Bold.copyWith(
                                    fontSize: 16,
                                    color: paper.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.journalModeNotebook} • $formattedDate',
                                  style: context.typo.captionBold.copyWith(
                                    fontSize: 11.5,
                                    color: paper.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: paper.badgeBg,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${l10n.notebookPageWord} ${page.pageNumber} / $totalPages',
                              style: context.typo.captionBold.copyWith(
                                fontSize: 11,
                                color: paper.badgeText,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 160),
                        child: Text(
                          page.content.trim().isNotEmpty
                              ? page.content.trim()
                              : '—',
                          style: context.typo.body.copyWith(
                            fontSize: 14.5,
                            height: NotebookPaperTheme.lineSpacing / 14.5,
                            color: paper.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.only(top: 10),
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
                            ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: Image.asset(
                                AppAssets.appIcon,
                                width: 24,
                                height: 24,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${l10n.journalSharedFrom} • ${l10n.journalFooterTagline}',
                                style: context.typo.caption.copyWith(
                                  fontSize: 10.5,
                                  color: paper.inkMuted,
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
    );
  }
}
