import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/onboarding/presentation/widgets/splash_screen.dart';
import 'package:wsidappp/shared/widgets/notification_permission_dialog.dart';

class _StartupDecision {
  const _StartupDecision({
    required this.route,
    this.extra,
  });

  final String route;
  final Object? extra;
}

/// Brand splash aligned with Figma `448:3734`, then routes to onboarding/auth/home.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  late final Future<AppUpdateCheckResult> _updateCheckFuture;
  late final Future<SharedPreferences> _prefsFuture;
  late final Future<_StartupDecision> _startupDecisionFuture;

  @override
  void initState() {
    super.initState();
    _updateCheckFuture = getIt<AppUpdateRepository>().checkForUpdate();
    _prefsFuture = SharedPreferences.getInstance();
    _startupDecisionFuture = _resolveStartupDecision();
  }

  Future<_StartupDecision> _resolveStartupDecision() async {
    final AuthCubit authCubit = context.read<AuthCubit>();
    final List<Object> results = await Future.wait<Object>(<Future<Object>>[
      _updateCheckFuture,
      _prefsFuture,
    ]);
    final AppUpdateCheckResult updateResult =
        results[0] as AppUpdateCheckResult;
    if (getIt.isRegistered<MaintenanceCubit>()) {
      getIt<MaintenanceCubit>().applyCheckResult(updateResult);
    }
    if (!updateResult.isMaintenance && updateResult.isUpdateRequired) {
      return _StartupDecision(
        route: RouteList.forceUpdate,
        extra: updateResult,
      );
    }

    final SharedPreferences prefs = results[1] as SharedPreferences;
    final bool hasCompletedOnboarding =
        prefs.getBool('has_seen_onboarding') ??
        prefs.getBool('has_completed_onboarding') ??
        prefs.getBool('onboarding_complete') ??
        false;
    if (!hasCompletedOnboarding) {
      return const _StartupDecision(route: RouteList.onboarding);
    }

    await authCubit.checkAuthStatus();
    final bool isAuthenticated = authCubit.state.maybeWhen(
      authenticated: (_) => true,
      error: (_, _) => getIt<SupabaseClient>().auth.currentSession != null,
      orElse: () => false,
    );
    return _StartupDecision(
      route: isAuthenticated ? RouteList.home : RouteList.auth,
    );
  }

  Future<void> _maybePromptForNotifications() async {
    final NotificationService notifications = getIt<NotificationService>();
    if (!notifications.shouldPromptFirstLaunchPermission()) {
      return;
    }
    if (!mounted) return;
    final bool? allow = await showNotificationPermissionDialog(context);
    if (!mounted) return;
    await notifications.completeFirstLaunchPermissionPrompt(
      userWantsNotifications: allow ?? false,
    );
    if (mounted) {
      await context.read<AppSettingsCubit>().loadSettings();
    }
  }

  Future<void> _navigate() async {
    if (!mounted) return;

    final _StartupDecision decision = await _startupDecisionFuture;
    if (!mounted) return;

    if (decision.route == RouteList.forceUpdate) {
      context.go(decision.route, extra: decision.extra);
      return;
    }

    await _maybePromptForNotifications();
    if (!mounted) return;

    context.go(decision.route, extra: decision.extra);
  }

  @override
  Widget build(BuildContext context) {
    return SplashScreen(
      onFinished: _navigate,
      holdAfter: Duration.zero,
      finalBackgroundColor: context.brand.splashBackground,
      wordmarkColor: const Color(0xFF4F795E),
      iconAsset: AppAssets.appIcon,
    );
  }
}
