import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:injectable/injectable.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/core/constants/supabase_tables.dart';
import 'package:wsidappp/features/app_update/data/services/play_store_in_app_update_service.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:wsidappp/features/app_update/domain/utils/semantic_version_comparator.dart';

@LazySingleton(as: AppUpdateRepository)
class AppUpdateRepositoryImpl implements AppUpdateRepository {
  const AppUpdateRepositoryImpl(this._supabase);

  final SupabaseClient _supabase;

  static const Duration _timeout = Duration(seconds: 4);

  @override
  Future<AppUpdateCheckResult> checkForUpdate() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String currentVersion =
          SemanticVersionComparator.normalize(packageInfo.version);

      // On Android, check Google Play first without triggering the system
      // overlay automatically — SplashPage routes to ForceUpdatePage first.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final AppUpdateInfo? playInfo =
            await PlayStoreInAppUpdateService.checkAvailability();
        if (playInfo != null) {
          return AppUpdateCheckResult(
            isUpdateRequired: true,
            currentVersion: currentVersion,
            config: AppVersionConfig(
              minSupportedVersion: currentVersion,
              latestVersion: '',
              androidStoreUrl: PlayStoreInAppUpdateService.playStoreUrl,
            ),
            isPlayStoreUpdateAvailable: true,
            immediateUpdateAllowed: playInfo.immediateUpdateAllowed,
          );
        }
      }

      final Map<String, dynamic>? row = await _supabase
          .from(SupabaseTables.appConfig)
          .select()
          .eq('id', 1)
          .maybeSingle()
          .timeout(_timeout);

      if (row == null) {
        return AppUpdateCheckResult.upToDate(currentVersion: currentVersion);
      }

      final AppVersionConfig config = AppVersionConfig.fromJson(row);
      final bool updateRequired = SemanticVersionComparator.isUpdateRequired(
        currentVersion: currentVersion,
        minSupportedVersion: config.minSupportedVersion,
      );

      return AppUpdateCheckResult(
        isUpdateRequired: updateRequired,
        currentVersion: currentVersion,
        config: config,
      );
    } catch (e) {
      // Fail-open: never block app entry when offline or config fetch fails.
      debugPrint('AppUpdateRepositoryImpl.checkForUpdate fail-open: $e');
      return const AppUpdateCheckResult.upToDate();
    }
  }
}
