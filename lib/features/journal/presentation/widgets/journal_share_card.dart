import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/journal/domain/entities/journal_entry.dart';
import 'package:wsidappp/features/journal/presentation/widgets/notebook_painters.dart';

/// Spiral-bound ruled notebook card matching the Da'oob Daily Journal design.
///
/// Always renders on warm ivory paper so both preview and exported PNG stories
/// look crisp and authentic regardless of Light/Dark app theme.
class JournalShareCard extends StatelessWidget {
  const JournalShareCard({
    super.key,
    required this.entry,
  });

  final JournalEntry entry;

  static const Color _paperBorder = NotebookPaperColors.paperBorder;
  static const Color _inkDark = NotebookPaperColors.inkDark;
  static const Color _inkMuted = NotebookPaperColors.inkMuted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final String formattedDate =
        DateFormat.yMMMd('en').format(entry.entryDate);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.14),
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
                painter: NotebookPaperPainter(isRtl: isRtl),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _paperBorder, width: 1.2),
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
                                    color: _inkDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${l10n.dailyJournal} • $formattedDate',
                                  style: context.typo.captionBold.copyWith(
                                    fontSize: 12,
                                    color: AppColors.green700,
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
                        iconColor: AppColors.green600,
                        prompt: l10n.journalDidWellPrompt,
                        answer: entry.didWell,
                      ),
                      const SizedBox(height: 16),

                      // Prompt 2
                      _NotebookPromptSection(
                        icon: Icons.warning_amber_rounded,
                        iconColor: const Color(0xFFD97706),
                        prompt: l10n.journalFailedBecausePrompt,
                        answer: entry.failedBecause,
                      ),
                      const SizedBox(height: 16),

                      // Prompt 3
                      _NotebookPromptSection(
                        icon: Icons.eco_outlined,
                        iconColor: AppColors.green600,
                        prompt: l10n.journalFixTomorrowPrompt,
                        answer: entry.fixTomorrow,
                      ),
                      const SizedBox(height: 22),

                      // Branding footer
                      Container(
                        padding: const EdgeInsets.only(top: 12),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(color: _paperBorder, width: 1),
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
                                      color: _inkDark,
                                    ),
                                  ),
                                  Text(
                                    l10n.journalFooterTagline,
                                    style: context.typo.caption.copyWith(
                                      fontSize: 10,
                                      color: _inkMuted,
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
          const Positioned(
            top: 0,
            left: 18,
            right: 18,
            height: 24,
            child: CustomPaint(
              painter: SpiralRingsPainter(),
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
  });

  final IconData icon;
  final Color iconColor;
  final String prompt;
  final String answer;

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
                  color: JournalShareCard._inkDark,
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
            color: hasAnswer
                ? JournalShareCard._inkDark
                : JournalShareCard._inkMuted,
          ),
        ),
      ],
    );
  }
}
