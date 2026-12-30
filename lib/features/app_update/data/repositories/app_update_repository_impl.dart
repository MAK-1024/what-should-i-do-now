import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:wsidappp/features/app_update/domain/utils/semantic_version_comparator.dart';

@LazySingleton(as: AppUpdateRepository)
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  const AppUpdateRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  static const Duration _timeout = Duration(seconds: 6);

  @override
  Future<AppVersionConfig?> fetchAppConfig() async {
    try {
      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.appConfig)
          .select()
          .eq('id', 1)
          .maybeSingle()
          .timeout(_timeout);

      if (row == null) {
        if (kDebugMode) {
          debugPrint(
            'AppUpdateRepositoryImpl.fetchAppConfig: row id=1 not found in ${SupabaseTables.appConfig}',
          );
        }
        return null;
      }

      final AppVersionConfig config = AppVersionConfig.fromJson(row);
      if (kDebugMode) {
        debugPrint(
          'AppUpdateRepositoryImpl.fetchAppConfig: isMaintenance=${config.isMaintenance}',
        );
      }
      return config;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppUpdateRepositoryImpl.fetchAppConfig fail-open: $e');
      }
      return null;
    }
  }

  @override
  Stream<AppVersionConfig> watchAppConfig() {
    try {
      return _supabase
          .from(SupabaseTables.appConfig)
          .stream(primaryKey: <String>['id'])
          .eq('id', 1)
          .where((List<Map<String, dynamic>> rows) => rows.isNotEmpty)
          .map(
            (List<Map<String, dynamic>> rows) =>
                AppVersionConfig.fromJson(rows.first),
          )
          .handleError((Object e) {
            if (kDebugMode) {
              debugPrint('AppUpdateRepositoryImpl.watchAppConfig error: $e');
            }
          });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('AppUpdateRepositoryImpl.watchAppConfig skipped: $e');
      }
      return const Stream<AppVersionConfig>.empty();
    }
  }

  @override
  Future<AppUpdateCheckResult> checkForUpdate() async {
    try {
      String currentVersion = '0.0.0';
      try {
        final PackageInfo packageInfo = await PackageInfo.fromPlatform();
        currentVersion =
            SemanticVersionComparator.normalize(packageInfo.version);
      } catch (e) {
        if (kDebugMode) {
          debugPrint('AppUpdateRepositoryImpl: PackageInfo failed: $e');
        }
      }

      // Check Maintenance Mode from `public.app_config` (`id = 1`).
      // Store update detection is handled automatically by `upgrader` on
      // Android (Google Play) and iOS (App Store).
      final AppVersionConfig? config = await fetchAppConfig();
      if (config != null && config.isMaintenance) {
        return AppUpdateCheckResult(
          isUpdateRequired: false,
          isMaintenance: true,
          currentVersion: currentVersion,
          config: config,
        );
      }

      return AppUpdateCheckResult.upToDate(
        currentVersion: currentVersion,
        config: config,
      );
    } catch (e) {
      // Fail-open: never block app entry when offline or config fetch fails.
      if (kDebugMode) {
        debugPrint('AppUpdateRepositoryImpl.checkForUpdate fail-open: $e');
      }
      return const AppUpdateCheckResult.upToDate();
    }
  }
}
