import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_cubit.dart';
import 'package:wsidappp/features/stats/presentation/cubit/streak_stats_state.dart';
import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';

enum WsidAppBarVariant { logo, main, sub }

/// Icon button · title (or logo) · icon button. Mirrors the Figma variants:
///
///  - [WsidAppBar.logo] : spacer · wordmark · profile
///  - [WsidAppBar.main] : spacer · title · profile
///  - [WsidAppBar.sub]  : back · title · profile
///
/// Colors and the title style come from the theme (light/dark app mode).
/// [WsidAppBar.sub] also accepts `dark: true` to force the dark look
/// (e.g. the timer screen) without changing the rest of the app.
class WsidAppBar extends StatelessWidget implements PreferredSizeWidget {
  const WsidAppBar.logo({
    super.key,
    this.showProfileAction = true,
    this.onLeadingPressed,
    this.onNotificationsPressed,
    this.onProfilePressed,
  }) : variant = WsidAppBarVariant.logo,
       title = '',
       dark = false;

  const WsidAppBar.main({
    super.key,
    this.title = "Da'oob",
    this.showProfileAction = true,
    this.onLeadingPressed,
    this.onNotificationsPressed,
    this.onProfilePressed,
  }) : variant = WsidAppBarVariant.main,
       dark = false;

  const WsidAppBar.sub({
    super.key,
    this.title = "Da'oob",
    this.dark = false,
    this.showProfileAction = true,
    this.onLeadingPressed,
    this.onNotificationsPressed,
    this.onProfilePressed,
  }) : variant = WsidAppBarVariant.sub;

  final WsidAppBarVariant variant;
  final String title;
  final bool showProfileAction;

  /// Forces the dark look regardless of the app theme ([WsidAppBar.sub] only).
  final bool dark;

  final VoidCallback? onLeadingPressed;
  final VoidCallback? onNotificationsPressed;
  final VoidCallback? onProfilePressed;

  void _openProfile(BuildContext context) {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router == null) return;
    final String currentLocation =
        router.routerDelegate.currentConfiguration.uri.path;
    if (currentLocation == RouteList.profile) return;
    router.push(RouteList.profile);
  }

  void _openStreakCalendar(BuildContext context) {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router == null) return;
    final String currentLocation =
        router.routerDelegate.currentConfiguration.uri.path;
    if (currentLocation == RouteList.streakCalendar) return;
    router.push(RouteList.streakCalendar);
  }

  void _openChallenges(BuildContext context) {
    final GoRouter? router = GoRouter.maybeOf(context);
    if (router == null) return;
    final String currentLocation =
        router.routerDelegate.currentConfiguration.uri.path;
    if (currentLocation == RouteList.challenges) return;
    router.push(RouteList.challenges);
  }

  int? _tryReadStreak(BuildContext context) {
    try {
      final StreakStatsState state = context.watch<StreakStatsCubit>().state;
      if (state is StreakStatsLoaded) return state.stats.currentStreak;
      return 0;
    } catch (_) {
      return null;
    }
  }

  @override
  Size get preferredSize {
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    final statusBar = view == null
        ? 0.0
        : view.padding.top / view.devicePixelRatio;
    final row = variant == WsidAppBarVariant.logo ? 53 : 48;
    // status bar + row + 16 bottom padding (+ 1 divider unless forced dark)
    return Size.fromHeight(statusBar + row + 16 + (dark ? 0 : 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSub = variant == WsidAppBarVariant.sub;
    final iconColor = dark ? Colors.white : theme.colorScheme.primary;
    final lightIcons = dark || theme.brightness == Brightness.dark;
    final int? currentStreak = isSub ? null : _tryReadStreak(context);
    bool onProfileRoute = false;
    try {
      onProfileRoute =
          GoRouterState.of(context).matchedLocation == RouteList.profile;
    } catch (_) {}
    final bool displayProfileAction = showProfileAction && !onProfileRoute;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          (lightIcons ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
              .copyWith(statusBarColor: Colors.transparent),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? AppColors.green900 : theme.appBarTheme.backgroundColor,
          border: dark
              ? null
              : Border(
                  bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Row(
              children: [
                if (isSub)
                  WsidIconButton(
                    icon: Icons.arrow_back_ios_new,
                    foregroundColor: iconColor,
                    tooltip: 'back',
                    onPressed:
                        onLeadingPressed ?? () => Navigator.maybePop(context),
                  )
                else if (onLeadingPressed != null)
                  WsidIconButton(
                    icon: Icons.menu,
                    foregroundColor: iconColor,
                    tooltip: 'menu',
                    onPressed: onLeadingPressed,
                  )
                else if (variant == WsidAppBarVariant.logo)
                  WsidIconButton(
                    key: const ValueKey<String>('appbar-challenges-btn'),
                    icon: Icons.emoji_events_outlined,
                    foregroundColor: iconColor,
                    tooltip: context.l10n.challenges,
                    onPressed: () => _openChallenges(context),
                  )
                else
                  const SizedBox(width: 48),
                Expanded(
                  child: variant == WsidAppBarVariant.logo
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            Localizations.localeOf(context).languageCode == 'ar'
                                ? 'دَؤوب'
                                : "Da'oob",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: (theme.appBarTheme.titleTextStyle ??
                                    theme.textTheme.titleLarge)
                                ?.copyWith(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      : Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: theme.appBarTheme.titleTextStyle?.copyWith(
                            color: dark ? AppColors.grey50 : null,
                          ),
                        ),
                ),
                if (!isSub && currentStreak != null)
                  _AppBarStreakPill(
                    streak: currentStreak,
                    isDark: lightIcons,
                    onTap: () => _openStreakCalendar(context),
                  ),
                if (displayProfileAction)
                  WsidIconButton(
                    svgAsset: AppAssets.navProfile,
                    foregroundColor: iconColor,
                    tooltip: 'profile',
                    onPressed: onProfilePressed ??
                        onNotificationsPressed ??
                        () => _openProfile(context),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Standard reusable application bar honoring project tokens and navigation patterns.
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.actions,
    this.bottom,
    this.showBackButton = true,
    this.leading,
    this.centerTitle = true,
    this.toolbarHeight = kToolbarHeight,
    this.backgroundColor,
  }) : assert(
         title != null || titleWidget != null,
         'Provide either a title or a titleWidget.',
       );

  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBackButton;
  final Widget? leading;
  final bool centerTitle;
  final double toolbarHeight;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    Widget? leadingWidget = leading;
    if (leadingWidget == null && showBackButton && context.canPop()) {
      leadingWidget = IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.pop(),
      );
    }

    return AppBar(
      centerTitle: centerTitle,
      title: titleWidget ?? Text(title!),
      leading: leadingWidget,
      automaticallyImplyLeading: false,
      toolbarHeight: toolbarHeight,
      backgroundColor: backgroundColor,
      actions: actions,
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}

class _AppBarStreakPill extends StatelessWidget {
  const _AppBarStreakPill({
    required this.streak,
    required this.isDark,
    required this.onTap,
  });

  final int streak;
  final bool isDark;
  final VoidCallback onTap;

  static const Color _flameOrange = Color(0xFFFF6B35);

  @override
  Widget build(BuildContext context) {
    final Color bg = isDark
        ? _flameOrange.withValues(alpha: 0.16)
        : _flameOrange.withValues(alpha: 0.12);
    final Color border = _flameOrange.withValues(alpha: isDark ? 0.35 : 0.28);
    final Color textColor = isDark ? Colors.white : const Color(0xFF1E293B);

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 4),
      child: Material(
        color: bg,
        shape: StadiumBorder(side: BorderSide(color: border)),
        child: InkWell(
          key: const ValueKey<String>('appbar-streak-pill'),
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: _flameOrange,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  '$streak',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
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
