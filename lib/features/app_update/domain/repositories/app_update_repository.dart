import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';

/// Contract for checking remote app configuration and version requirements.
abstract interface class AppUpdateRepository {
  /// Fetches `public.app_config` (row `id = 1`) and checks maintenance first,
  /// then Google Play / semantic version requirements.
  ///
  /// Must fail-open (returning up-to-date / non-maintenance) when offline.
  Future<AppUpdateCheckResult> checkForUpdate();

  /// Fetches `public.app_config` (row `id = 1`). Returns `null` when offline or
  /// on error (fail-open).
  Future<AppVersionConfig?> fetchAppConfig();

  /// Subscribes to Supabase Realtime changes on `public.app_config` (`id = 1`).
  Stream<AppVersionConfig> watchAppConfig();
}
