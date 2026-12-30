import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_state.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/account_info_card.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/preferences_card.dart';
import 'package:wsidappp/shared/widgets/shimmer/wsid_shimmer.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/profile_header_card.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

/// Profile page: identity, app-wide preferences and account actions.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) => getIt<ProfileCubit>()..loadProfile(),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  String? _actionError(ProfileState state, AppLocalizations l10n) =>
      state.maybeWhen(
        loaded: (_, _, String? actionError, actionErrorCode) =>
            actionErrorCode?.toLocalizedMessage(l10n) ?? actionError,
        orElse: () => null,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: WsidAppBar.sub(
        title: l10n.profile,
        showProfileAction: false,
      ),
      body: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (_, ProfileState current) =>
            _actionError(current, l10n) != null ||
            current.maybeWhen(error: (_, _) => true, orElse: () => false),
        listener: (BuildContext context, ProfileState state) {
          final String? loadError =
              state.mapOrNull(error: (e) => e.message);
          if (loadError != null) {
            final lower = loadError.toLowerCase();
            if (lower.contains('user_not_found') ||
                lower.contains('user from sub claim in jwt does not exist')) {
              context.read<AuthCubit>().forceLocalSignOut();
            }
            return;
          }
          final String? message = _actionError(state, l10n);
          if (message == null) return;
          WsidSnackBar.showError(context, message);
        },
        buildWhen: (_, ProfileState current) =>
            _actionError(current, l10n) == null,
        builder: (BuildContext context, ProfileState state) {
          return state.when(
            initial: () => const WsidShimmerProfileBody(),
            loading: () => const WsidShimmerProfileBody(),
            loaded: (UserProfile profile, bool isSaving, _, _) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: <Widget>[
                ProfileHeaderCard(profile: profile, isSaving: isSaving),
                const SizedBox(height: 16),
                const _StreakStatsTile(),
                const SizedBox(height: 12),
                const _JournalTile(),
                const SizedBox(height: 12),
                const _NotificationsTile(),
                const SizedBox(height: 24),
                const PreferencesCard(),
                const SizedBox(height: 24),
                AccountInfoCard(isBusy: isSaving),
              ],
            ),
            error: (String message, errorCode) => _ErrorBody(
              message: errorCode?.toLocalizedMessage(l10n) ?? message,
            ),
          );
        },
      ),
    );
  }
}

class _StreakStatsTile extends StatelessWidget {
  const _StreakStatsTile();

  static const Color _flameOrange = Color(0xFFFF6B35);

  int _readStreak(BuildContext context) {
    try {
      final StreakStatsState state = context.watch<StreakStatsCubit>().state;
      if (state is StreakStatsLoaded) return state.stats.currentStreak;
    } catch (_) {}
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final int streak = _readStreak(context);

    return BrandSurfaceCard(
      child: ListTile(
        key: const ValueKey<String>('profile-streak-stats-tile'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _flameOrange.withValues(alpha: 0.14),
            borderRadius: context.radius.md,
          ),
          child: const Icon(
            Icons.local_fire_department_rounded,
            color: _flameOrange,
          ),
        ),
        title: Text(
          l10n.streakAndStats,
          style: context.typo.title2Bold.copyWith(
            color: context.isLightTheme
                ? brand.headlineText
                : context.colors.onSurface,
          ),
        ),
        subtitle: Text(
          l10n.daysStreak(streak),
          style: context.metaTextStyle,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: brand.mutedText,
        ),
        onTap: () => context.push(RouteList.streakStats),
      ),
    );
  }
}

class _JournalTile extends StatelessWidget {
  const _JournalTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return BrandSurfaceCard(
      child: ListTile(
        key: const ValueKey<String>('profile-journal-tile'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: brand.primaryAction.withValues(alpha: 0.14),
            borderRadius: context.radius.md,
          ),
          child: Icon(
            Icons.menu_book_rounded,
            color: brand.primaryAction,
          ),
        ),
        title: Text(
          l10n.dailyJournal,
          style: context.typo.title2Bold.copyWith(
            color: context.isLightTheme
                ? brand.headlineText
                : context.colors.onSurface,
          ),
        ),
        subtitle: Text(
          l10n.writeTodaysEntry,
          style: context.metaTextStyle,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: brand.mutedText,
        ),
        onTap: () => context.push(RouteList.journal),
      ),
    );
  }
}

class _NotificationsTile extends StatelessWidget {
  const _NotificationsTile();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;

    return BrandSurfaceCard(
      child: ListTile(
        key: const ValueKey<String>('profile-notifications-tile'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: brand.primaryAction.withValues(alpha: 0.14),
            borderRadius: context.radius.md,
          ),
          child: Icon(
            Icons.notifications_active_outlined,
            color: brand.primaryAction,
          ),
        ),
        title: Text(
          l10n.notificationsSectionTitle,
          style: context.typo.title2Bold.copyWith(
            color: context.isLightTheme
                ? brand.headlineText
                : context.colors.onSurface,
          ),
        ),
        subtitle: Text(
          l10n.notificationsSubtitle,
          style: context.metaTextStyle,
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: brand.mutedText,
        ),
        onTap: () => context.push(RouteList.notifications),
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.error_outline, size: 48, color: context.colors.error),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: context.txt.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<ProfileCubit>().loadProfile(),
              child: Text(context.l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
