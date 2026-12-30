import 'package:equatable/equatable.dart';

/// Remote version and maintenance configuration fetched from `public.app_config`.
class AppVersionConfig extends Equatable {
  const AppVersionConfig({
    required this.minSupportedVersion,
    required this.latestVersion,
    this.androidStoreUrl,
    this.iosStoreUrl,
    this.webAppUrl,
    this.isMaintenance = false,
    this.maintenanceTitleEn,
    this.maintenanceTitleAr,
    this.maintenanceMessageEn,
    this.maintenanceMessageAr,
  });

  final String minSupportedVersion;
  final String latestVersion;
  final String? androidStoreUrl;
  final String? iosStoreUrl;
  final String? webAppUrl;
  final bool isMaintenance;
  final String? maintenanceTitleEn;
  final String? maintenanceTitleAr;
  final String? maintenanceMessageEn;
  final String? maintenanceMessageAr;

  factory AppVersionConfig.fromJson(Map<String, dynamic> json) {
    return AppVersionConfig(
      minSupportedVersion:
          (json['min_supported_version'] as String?)?.trim() ?? '0.0.0',
      latestVersion: (json['latest_version'] as String?)?.trim() ??
          (json['min_supported_version'] as String?)?.trim() ??
          '0.0.0',
      androidStoreUrl: (json['android_store_url'] as String?)?.trim(),
      iosStoreUrl: (json['ios_store_url'] as String?)?.trim(),
      webAppUrl: (json['web_app_url'] as String?)?.trim(),
      isMaintenance: json['is_maintenance'] == true,
      maintenanceTitleEn: (json['maintenance_title_en'] as String?)?.trim(),
      maintenanceTitleAr: (json['maintenance_title_ar'] as String?)?.trim(),
      maintenanceMessageEn:
          (json['maintenance_message_en'] as String?)?.trim(),
      maintenanceMessageAr:
          (json['maintenance_message_ar'] as String?)?.trim(),
    );
  }

  String? localizedMaintenanceTitle(String languageCode) {
    if (languageCode == 'ar') {
      if (maintenanceTitleAr != null && maintenanceTitleAr!.isNotEmpty) {
        return maintenanceTitleAr;
      }
      return maintenanceTitleEn;
    }
    if (maintenanceTitleEn != null && maintenanceTitleEn!.isNotEmpty) {
      return maintenanceTitleEn;
    }
    return maintenanceTitleAr;
  }

  String? localizedMaintenanceMessage(String languageCode) {
    if (languageCode == 'ar') {
      if (maintenanceMessageAr != null && maintenanceMessageAr!.isNotEmpty) {
        return maintenanceMessageAr;
      }
      return maintenanceMessageEn;
    }
    if (maintenanceMessageEn != null && maintenanceMessageEn!.isNotEmpty) {
      return maintenanceMessageEn;
    }
    return maintenanceMessageAr;
  }

  @override
  List<Object?> get props => <Object?>[
        minSupportedVersion,
        latestVersion,
        androidStoreUrl,
        iosStoreUrl,
        webAppUrl,
        isMaintenance,
        maintenanceTitleEn,
        maintenanceTitleAr,
        maintenanceMessageEn,
        maintenanceMessageAr,
      ];
}

/// Outcome of checking the installed app version against [AppVersionConfig]
/// or Google Play In-App Updates.
class AppUpdateCheckResult extends Equatable {
  const AppUpdateCheckResult({
    required this.isUpdateRequired,
    required this.currentVersion,
    this.config,
    this.isPlayStoreUpdateAvailable = false,
    this.immediateUpdateAllowed = false,
    this.isMaintenance = false,
  });

  const AppUpdateCheckResult.upToDate({
    this.currentVersion = '',
    this.config,
  })  : isUpdateRequired = false,
        isPlayStoreUpdateAvailable = false,
        immediateUpdateAllowed = false,
        isMaintenance = false;

  final bool isUpdateRequired;
  final String currentVersion;
  final AppVersionConfig? config;
  final bool isPlayStoreUpdateAvailable;
  final bool immediateUpdateAllowed;
  final bool isMaintenance;

  @override
  List<Object?> get props => <Object?>[
        isUpdateRequired,
        currentVersion,
        config,
        isPlayStoreUpdateAvailable,
        immediateUpdateAllowed,
        isMaintenance,
      ];
}
