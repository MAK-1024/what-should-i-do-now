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

  static const Duration _timeout = Duration(seconds: 4);

  @override
  Future<AppUpdateCheckResult> checkForUpdate() async {
    try {
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();
      final String currentVersion =
          SemanticVersionComparator.normalize(packageInfo.version);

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
