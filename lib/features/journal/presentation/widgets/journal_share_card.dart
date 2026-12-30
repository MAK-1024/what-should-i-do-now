import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/presentation/widgets/notebook_painters.dart';

/// Spiral-bound ruled notebook card matching the Da'oob Daily Journal design.
///
/// Uses [NotebookPaperTheme.of(context)] by default so Light Mode uses warm
/// ivory paper and Dark Mode uses cohesive dark charcoal paper. Pass
/// [paperTheme] explicitly (e.g., [NotebookPaperTheme.light]) if forcing a
/// specific export style.
class JournalShareCard extends StatelessWidget {
  const JournalShareCard({
    super.key,
    required this.entry,
    this.paperTheme,
  });

  final JournalEntry entry;
  final NotebookPaperTheme? paperTheme;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final NotebookPaperTheme paper =
        paperTheme ?? NotebookPaperTheme.of(context);
    final String formattedDate =
        DateFormat.yMMMd('en').format(entry.entryDate);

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
                    border: Border.all(color: paper.paperBorder, width: 1.2),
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
                      // Header: App Logo + Brand + Daily Journal + Date
                      Row(
                        children: <Widget>[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              AppAssets.appIcon,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  "Da'oob • دَؤوب",
                                  style: context.typo.h3Bold.copyWith(
                                    fontSize: 18,
                                    color: paper.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.dailyJournal} • $formattedDate',
                                  style: context.typo.captionBold.copyWith(
                                    fontSize: 12,
                                    color: paper.accent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Prompt 1
                      _NotebookPromptSection(
                        icon: Icons.track_changes_rounded,
                        iconColor: paper.accent,
                        prompt: l10n.journalDidWellPrompt,
                        answer: entry.didWell,
                        paper: paper,
                      ),
                      const SizedBox(height: 16),

                      // Prompt 2
                      _NotebookPromptSection(
                        icon: Icons.warning_amber_rounded,
                        iconColor: paper.warningAccent,
                        prompt: l10n.journalFailedBecausePrompt,
                        answer: entry.failedBecause,
                        paper: paper,
                      ),
                      const SizedBox(height: 16),

                      // Prompt 3
                      _NotebookPromptSection(
                        icon: Icons.eco_outlined,
                        iconColor: paper.accent,
                        prompt: l10n.journalFixTomorrowPrompt,
                        answer: entry.fixTomorrow,
                        paper: paper,
                      ),
                      const SizedBox(height: 22),

                      // Branding footer
                      Container(
                        padding: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: paper.paperBorder, width: 1),
                          ),
                        ),
                        child: Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(7),
                              child: Image.asset(
                                AppAssets.appIcon,
                                width: 26,
                                height: 26,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    l10n.journalSharedFrom,
                                    style: context.typo.captionBold.copyWith(
                                      fontSize: 11,
                                      color: paper.ink,
                                    ),
                                  ),
                                  Text(
                                    l10n.journalFooterTagline,
                                    style: context.typo.caption.copyWith(
                                      fontSize: 10,
                                      color: paper.inkMuted,
                                    ),
                                  ),
                                ],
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

          // Spiral wire rings along top edge
          Positioned(
            top: 0,
            left: 18,
            right: 18,
            height: 24,
            child: CustomPaint(
              painter: SpiralRingsPainter(theme: paper),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotebookPromptSection extends StatelessWidget {
  const _NotebookPromptSection({
    required this.icon,
    required this.iconColor,
    required this.prompt,
    required this.answer,
    required this.paper,
  });

  final IconData icon;
  final Color iconColor;
  final String prompt;
  final String answer;
  final NotebookPaperTheme paper;

  @override
  Widget build(BuildContext context) {
    final bool hasAnswer = answer.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 17, color: iconColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                prompt,
                style: context.typo.bodyBold.copyWith(
                  fontSize: 14,
                  color: paper.ink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          hasAnswer ? answer.trim() : '—',
          style: context.typo.body.copyWith(
            fontSize: 13.5,
            height: 1.55,
            color: hasAnswer ? paper.ink : paper.inkMuted,
          ),
        ),
      ],
    );
  }
}
