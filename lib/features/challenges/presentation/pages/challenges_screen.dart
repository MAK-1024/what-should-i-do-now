import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/challenges/domain/entities/challenge.dart';
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_cubit.dart';
import 'package:wsidappp/features/challenges/presentation/cubit/challenges_state.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/mascot_state_view.dart';
import 'package:wsidappp/shared/widgets/shimmer/wsid_shimmer.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_confirmation_dialog.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Displays Blind Reveal Accountability Challenges for the authenticated user.
class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key, this.cubit});

  final ChallengesCubit? cubit;

  @override
  Widget build(BuildContext context) {
    if (cubit != null) {
      return BlocProvider<ChallengesCubit>.value(
        value: cubit!,
        child: const _ChallengesView(),
      );
    }
    return BlocProvider<ChallengesCubit>(
      create: (_) => getIt<ChallengesCubit>()..loadChallenges(),
      child: const _ChallengesView(),
    );
  }
}

class _ChallengesView extends StatelessWidget {
  const _ChallengesView();

  Future<void> _openCreateSheet(BuildContext context) async {
    final ChallengesCubit cubit = context.read<ChallengesCubit>();
    final l10n = context.l10n;
    final bool? created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CreateChallengeSheet(cubit: cubit),
    );
    if (created == true && context.mounted) {
      WsidSnackBar.showSuccess(context, l10n.challengeCreatedSuccess);
    }
  }

  Future<void> _openJoinSheet(BuildContext context) async {
    final ChallengesCubit cubit = context.read<ChallengesCubit>();
    final l10n = context.l10n;
    final bool? joined = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _JoinChallengeSheet(cubit: cubit),
    );
    if (joined == true && context.mounted) {
      WsidSnackBar.showSuccess(context, l10n.challengeJoinedSuccess);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return Scaffold(
      backgroundColor: brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.challenges),
      body: BlocConsumer<ChallengesCubit, ChallengesState>(
        listenWhen: (_, ChallengesState current) =>
            current is ChallengesLoaded && current.actionErrorMessage != null,
        listener: (BuildContext context, ChallengesState state) {
          if (state is ChallengesLoaded && state.actionErrorMessage != null) {
            WsidSnackBar.showError(context, state.actionErrorMessage!);
            context.read<ChallengesCubit>().clearActionMessages();
          }
        },
        builder: (BuildContext context, ChallengesState state) {
          return switch (state) {
            ChallengesInitial() || ChallengesLoading() =>
              const WsidShimmerPageLoader(),
            ChallengesUnauthenticated() => MascotStateView.empty(
                title: l10n.signInRequiredChallenges,
                subtitle: l10n.signInRequiredChallengesSubtitle,
                actionLabel: l10n.logInButton,
                actionIcon: Icons.login_rounded,
                onAction: () => GoRouter.maybeOf(context)?.go(RouteList.auth),
              ),
            ChallengesError(:final String message) => MascotStateView.error(
                title: l10n.somethingWentWrong,
                subtitle: message,
                actionLabel: l10n.retry,
                onAction: () =>
                    context.read<ChallengesCubit>().loadChallenges(),
              ),
            ChallengesLoaded(:final List<Challenge> challenges, :final bool isBusy) =>
              RefreshIndicator(
                onRefresh: () =>
                    context.read<ChallengesCubit>().loadChallenges(),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: WsidButton(
                            key: const ValueKey<String>(
                              'challenges-create-btn',
                            ),
                            onPressed:
                                isBusy ? null : () => _openCreateSheet(context),
                            label: l10n.createChallenge,
                            icon: Icons.add_rounded,
                            variant: WsidButtonVariant.primary,
                            size: WsidButtonSize.medium,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: WsidButton(
                            key: const ValueKey<String>('challenges-join-btn'),
                            onPressed:
                                isBusy ? null : () => _openJoinSheet(context),
                            label: l10n.joinWithCode,
                            icon: Icons.vpn_key_outlined,
                            variant: WsidButtonVariant.outlined,
                            size: WsidButtonSize.medium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (challenges.isEmpty)
                      MascotStateView.empty(
                        title: l10n.noChallengesTitle,
                        subtitle: l10n.noChallengesSubtitle,
                      )
                    else
                      for (int i = 0; i < challenges.length; i++) ...<Widget>[
                        if (i > 0) const SizedBox(height: 16),
                        _ChallengeCard(
                          challenge: challenges[i],
                          currentUserId:
                              context.read<ChallengesCubit>().currentUserId ??
                                  '',
                          isBusy: isBusy,
                          onCheckIn: () async {
                            final bool ok = await context
                                .read<ChallengesCubit>()
                                .checkInToday(challenges[i].id);
                            if (ok && context.mounted) {
                              WsidSnackBar.showSuccess(
                                context,
                                l10n.checkedInSuccess,
                              );
                            }
                          },
                          onDeleteChallenge: () async {
                            final bool confirmed =
                                await WsidConfirmationDialog.show(
                              context,
                              title: l10n.deleteChallenge,
                              message: l10n.deleteChallengeConfirmMessage,
                              confirmLabel: l10n.delete,
                              cancelLabel: l10n.cancel,
                              isDestructive: true,
                            );
                            if (!confirmed || !context.mounted) return;
                            final bool ok = await context
                                .read<ChallengesCubit>()
                                .deleteChallenge(challenges[i].id);
                            if (ok && context.mounted) {
                              WsidSnackBar.showSuccess(
                                context,
                                l10n.challengeDeletedSuccess,
                              );
                            }
                          },
                          onLeaveChallenge: () async {
                            final bool confirmed =
                                await WsidConfirmationDialog.show(
                              context,
                              title: l10n.leaveChallenge,
                              message: l10n.leaveChallengeConfirmMessage,
                              confirmLabel: l10n.leaveChallenge,
                              cancelLabel: l10n.cancel,
                              isDestructive: true,
                            );
                            if (!confirmed || !context.mounted) return;
                            final bool ok = await context
                                .read<ChallengesCubit>()
                                .leaveChallenge(challenges[i].id);
                            if (ok && context.mounted) {
                              WsidSnackBar.showSuccess(
                                context,
                                l10n.challengeLeftSuccess,
                              );
                            }
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          };
        },
      ),
    );
  }
}

class _ChallengeCard extends StatefulWidget {
  const _ChallengeCard({
    required this.challenge,
    required this.currentUserId,
    required this.isBusy,
    required this.onCheckIn,
    required this.onDeleteChallenge,
    required this.onLeaveChallenge,
  });

  final Challenge challenge;
  final String currentUserId;
  final bool isBusy;
  final VoidCallback onCheckIn;
  final VoidCallback onDeleteChallenge;
  final VoidCallback onLeaveChallenge;

  @override
  State<_ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends State<_ChallengeCard> {
  bool _historyExpanded = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isLight = context.isLightTheme;
    final DateTime today = Challenge.normalizeDay(DateTime.now());
    final bool checkedInToday =
        widget.challenge.hasCheckedInOn(widget.currentUserId, today);
    final List<DateTime> pastDays = widget.challenge.pastDaysToReveal();

    String memberLabel(ChallengeMember m, int index) {
      final bool isSelf = m.userId == widget.currentUserId;
      final String? name = m.displayName?.trim();
      if (isSelf) {
        return (name != null && name.isNotEmpty)
            ? '$name (${l10n.youLabel})'
            : l10n.youLabel;
      }
      return (name != null && name.isNotEmpty) ? name : '#${index + 1}';
    }

    final String dateRange =
        '${DateFormat.MMMd('en').format(widget.challenge.startDate)} – ${DateFormat.MMMd('en').format(widget.challenge.endDate)}';

    return BrandSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Text(
                  widget.challenge.title,
                  style: context.typo.h3Bold.copyWith(
                    fontSize: 18,
                    color: brand.headlineText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: widget.challenge.inviteCode),
                  );
                  WsidSnackBar.showSuccess(context, l10n.inviteCodeCopied);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: brand.primaryAction.withValues(
                      alpha: isLight ? 0.12 : 0.18,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: brand.primaryAction.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        widget.challenge.inviteCode,
                        style: context.typo.captionBold.copyWith(
                          color: brand.primaryAction,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(
                        Icons.copy_rounded,
                        size: 14,
                        color: brand.primaryAction,
                      ),
                    ],
                  ),
                ),
              ),
              PopupMenuButton<String>(
                key: ValueKey<String>(
                  'challenge-menu-${widget.challenge.id}',
                ),
                color: context.colors.surface,
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert_rounded,
                  size: 20,
                  color: brand.mutedText,
                ),
                onSelected: (String value) {
                  if (value == 'delete') {
                    widget.onDeleteChallenge();
                  } else if (value == 'leave') {
                    widget.onLeaveChallenge();
                  }
                },
                itemBuilder: (BuildContext context) {
                  final bool isCreator =
                      widget.challenge.createdBy == widget.currentUserId;
                  if (isCreator) {
                    return <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: context.colors.error,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              l10n.deleteChallenge,
                              style: TextStyle(color: context.colors.error),
                            ),
                          ],
                        ),
                      ),
                    ];
                  }
                  return <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'leave',
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.logout_rounded,
                            size: 18,
                            color: brand.bodyText,
                          ),
                          const SizedBox(width: 8),
                          Text(l10n.leaveChallenge),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: <Widget>[
              _MetaChip(
                icon: Icons.calendar_today_outlined,
                label: dateRange,
              ),
              if (widget.challenge.targetMinutes > 0)
                _MetaChip(
                  icon: Icons.timer_outlined,
                  label: l10n.minutesShort(widget.challenge.targetMinutes),
                ),
              _MetaChip(
                icon: Icons.group_outlined,
                label: l10n.membersCountLabel(widget.challenge.memberCount),
              ),
              if (widget.challenge.isBlind)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: brand.warningAccent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.visibility_off_outlined,
                        size: 12,
                        color: brand.warningAccent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.mysteryModeBadge,
                        style: context.typo.captionBold.copyWith(
                          color: brand.warningAccent,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Today's Progress (Live vs. Blind Reveal)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.colors.surfaceContainerHighest.withValues(
                alpha: isLight ? 0.35 : 0.55,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: brand.cardBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      widget.challenge.isBlind
                          ? Icons.visibility_off_outlined
                          : Icons.group_outlined,
                      size: 16,
                      color: brand.primaryAction,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        widget.challenge.isBlind
                            ? l10n.blindRevealTodayTitle
                            : l10n.liveProgressTodayTitle,
                        style: context.typo.captionBold.copyWith(
                          color: brand.headlineText,
                        ),
                      ),
                    ),
                    if (widget.challenge.isBlind)
                      Text(
                        l10n.blindRevealHint,
                        style: context.typo.caption.copyWith(
                          color: brand.mutedText,
                          fontSize: 11,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (int i = 0; i < widget.challenge.members.length; i++)
                      Builder(
                        builder: (BuildContext context) {
                          final ChallengeMember m = widget.challenge.members[i];
                          final bool isSelf =
                              m.userId == widget.currentUserId;
                          final bool locked =
                              widget.challenge.isBlind && !isSelf;
                          return _MemberStatusBadge(
                            label: memberLabel(m, i),
                            isCompleted: locked
                                ? false
                                : widget.challenge
                                    .hasCheckedInOn(m.userId, today),
                            isLocked: locked,
                          );
                        },
                      ),
                    if (widget.challenge.members.isEmpty)
                      _MemberStatusBadge(
                        label: l10n.youLabel,
                        isCompleted: checkedInToday,
                        isLocked: false,
                      ),
                  ],
                ),
              ],
            ),
          ),

          // Past Days Reveal Strip
          if (pastDays.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () =>
                  setState(() => _historyExpanded = !_historyExpanded),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.auto_awesome_outlined,
                      size: 16,
                      color: brand.warningAccent,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.pastDaysReveal,
                        style: context.typo.captionBold.copyWith(
                          color: brand.headlineText,
                        ),
                      ),
                    ),
                    Icon(
                      _historyExpanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 20,
                      color: brand.mutedText,
                    ),
                  ],
                ),
              ),
            ),
            if (_historyExpanded)
              Column(
                children: <Widget>[
                  for (final DateTime day in pastDays)
                    _PastDayRevealRow(
                      day: day,
                      challenge: widget.challenge,
                      currentUserId: widget.currentUserId,
                    ),
                ],
              )
                  .animate()
                  .fadeIn(duration: AppMotion.of(context, AppMotion.medium))
                  .slideY(begin: -0.05, end: 0),
          ],

          const SizedBox(height: 16),
          if (checkedInToday)
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: brand.primaryAction.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: brand.primaryAction.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: brand.primaryAction,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    l10n.checkedInToday,
                    style: context.typo.bodyBold.copyWith(
                      color: brand.primaryAction,
                    ),
                  ),
                ],
              ),
            )
          else
            WsidButton(
              onPressed: widget.isBusy ? null : widget.onCheckIn,
              label: l10n.checkInToday,
              icon: Icons.check_rounded,
              variant: WsidButtonVariant.primary,
              size: WsidButtonSize.medium,
              isExpanded: true,
            ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: brand.mutedText),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.typo.caption.copyWith(color: brand.bodyText),
        ),
      ],
    );
  }
}

class _MemberStatusBadge extends StatelessWidget {
  const _MemberStatusBadge({
    required this.label,
    required this.isCompleted,
    required this.isLocked,
  });

  final String label;
  final bool isCompleted;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final bool isLight = context.isLightTheme;

    if (isLocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: context.colors.surfaceContainerHighest.withValues(
            alpha: isLight ? 0.55 : 0.45,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: context.colors.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.lock_outline_rounded,
              size: 13,
              color: context.colors.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Text(
              '$label · ?',
              style: context.typo.captionBold.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final Color fg =
        isCompleted ? brand.primaryAction : context.colors.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isCompleted
            ? brand.primaryAction.withValues(alpha: 0.14)
            : context.colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? brand.primaryAction
              : context.colors.outlineVariant,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(
            isCompleted
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: context.typo.captionBold.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

class _PastDayRevealRow extends StatelessWidget {
  const _PastDayRevealRow({
    required this.day,
    required this.challenge,
    required this.currentUserId,
  });

  final DateTime day;
  final Challenge challenge;
  final String currentUserId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final String dayLabel = DateFormat.MMMd('en').format(day);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 58,
            child: Text(
              dayLabel,
              style: context.typo.caption.copyWith(color: brand.mutedText),
            ),
          ),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: <Widget>[
                for (int i = 0; i < challenge.members.length; i++)
                  Builder(
                    builder: (BuildContext context) {
                      final ChallengeMember m = challenge.members[i];
                      final bool done = challenge.hasCheckedInOn(m.userId, day);
                      final String name = m.userId == currentUserId
                          ? l10n.youLabel
                          : (m.displayName ?? '#${i + 1}');
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            done
                                ? Icons.check_circle_rounded
                                : Icons.circle_outlined,
                            size: 14,
                            color: done ? brand.primaryAction : brand.mutedText,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            name,
                            style: context.typo.caption.copyWith(
                              color: done
                                  ? brand.headlineText
                                  : brand.mutedText,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateChallengeSheet extends StatefulWidget {
  const _CreateChallengeSheet({required this.cubit});

  final ChallengesCubit cubit;

  @override
  State<_CreateChallengeSheet> createState() => _CreateChallengeSheetState();
}

class _CreateChallengeSheetState extends State<_CreateChallengeSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _minutesController = TextEditingController();
  DateTime _startDate = Challenge.normalizeDay(DateTime.now());
  DateTime _endDate =
      Challenge.normalizeDay(DateTime.now().add(const Duration(days: 6)));
  bool _isBlind = false;
  bool _submitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _minutesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final DateTime initial = isStart ? _startDate : _endDate;
    final DateTime first = isStart
        ? Challenge.normalizeDay(DateTime.now())
        : _startDate;
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? first : initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 6));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final int targetMinutes =
        int.tryParse(_minutesController.text.trim()) ?? 0;
    final bool ok = await widget.cubit.createChallenge(
      title: _titleController.text.trim(),
      targetMinutes: targetMinutes,
      startDate: _startDate,
      endDate: _endDate,
      isBlind: _isBlind,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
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
        decoration: BoxDecoration(
          color: isLight ? Colors.white : context.colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.createChallenge,
                  style: context.typo.h3Bold.copyWith(
                    color: brand.headlineText,
                  ),
                ),
                const SizedBox(height: 16),
                WsidTextField(
                  controller: _titleController,
                  label: l10n.challengeTitleLabel,
                  hintText: l10n.challengeTitleHint,
                  prefixIcon: Icons.emoji_events_outlined,
                  isRequired: true,
                  validator: (String? v) =>
                      (v == null || v.trim().isEmpty)
                          ? l10n.challengeTitleRequired
                          : null,
                ),
                const SizedBox(height: 14),
                WsidTextField(
                  controller: _minutesController,
                  label: l10n.targetMinutesOptional,
                  hintText: l10n.minutesHint,
                  prefixIcon: Icons.timer_outlined,
                  isRequired: false,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: true),
                        icon: const Icon(Icons.calendar_today_outlined, size: 16),
                        label: Text(
                          '${l10n.startDate}: ${DateFormat.MMMd('en').format(_startDate)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _pickDate(isStart: false),
                        icon: const Icon(Icons.event_outlined, size: 16),
                        label: Text(
                          '${l10n.endDate}: ${DateFormat.MMMd('en').format(_endDate)}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _isBlind,
                  onChanged: (bool value) => setState(() => _isBlind = value),
                  title: Text(
                    l10n.blindModeToggleTitle,
                    style: context.typo.bodyBold.copyWith(
                      color: brand.headlineText,
                    ),
                  ),
                  subtitle: Text(
                    l10n.blindModeToggleSubtitle,
                    style: context.typo.caption.copyWith(
                      color: brand.mutedText,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                WsidButton(
                  onPressed: _submitting ? null : _submit,
                  isLoading: _submitting,
                  label: l10n.createChallenge,
                  isExpanded: true,
                  size: WsidButtonSize.large,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JoinChallengeSheet extends StatefulWidget {
  const _JoinChallengeSheet({required this.cubit});

  final ChallengesCubit cubit;

  @override
  State<_JoinChallengeSheet> createState() => _JoinChallengeSheetState();
}

class _JoinChallengeSheetState extends State<_JoinChallengeSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);
    final bool ok = await widget.cubit.joinByCode(_codeController.text);
    if (!mounted) return;
    setState(() => _submitting = false);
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
        decoration: BoxDecoration(
          color: isLight ? Colors.white : context.colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                l10n.joinWithCode,
                style: context.typo.h3Bold.copyWith(color: brand.headlineText),
              ),
              const SizedBox(height: 16),
              Directionality(
                textDirection: TextDirection.ltr,
                child: WsidTextField(
                  controller: _codeController,
                  label: l10n.inviteCode,
                  hintText: l10n.inviteCodeHint,
                  prefixIcon: Icons.vpn_key_outlined,
                  isRequired: true,
                  textInputAction: TextInputAction.done,
                  validator: (String? v) =>
                      (v == null || v.trim().length != 6)
                          ? l10n.inviteCodeInvalid
                          : null,
                ),
              ),
              const SizedBox(height: 20),
              WsidButton(
                onPressed: _submitting ? null : _submit,
                isLoading: _submitting,
                label: l10n.joinWithCode,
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
