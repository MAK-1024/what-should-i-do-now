import 'package:equatable/equatable.dart';

/// Remote version configuration fetched from `public.app_config`.
class AppVersionConfig extends Equatable {
  const AppVersionConfig({
    required this.minSupportedVersion,
    required this.latestVersion,
    this.androidStoreUrl,
    this.iosStoreUrl,
    this.webAppUrl,
  });

  final String minSupportedVersion;
  final String latestVersion;
  final String? androidStoreUrl;
  final String? iosStoreUrl;
  final String? webAppUrl;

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
    );
  }

  @override
  List<Object?> get props => <Object?>[
        minSupportedVersion,
        latestVersion,
        androidStoreUrl,
        iosStoreUrl,
        webAppUrl,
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
  });

  const AppUpdateCheckResult.upToDate({
    this.currentVersion = '',
    this.config,
  })  : isUpdateRequired = false,
        isPlayStoreUpdateAvailable = false,
        immediateUpdateAllowed = false;

  final bool isUpdateRequired;
  final String currentVersion;
  final AppVersionConfig? config;
  final bool isPlayStoreUpdateAvailable;
  final bool immediateUpdateAllowed;

  @override
  List<Object?> get props => <Object?>[
        isUpdateRequired,
        currentVersion,
        config,
        isPlayStoreUpdateAvailable,
        immediateUpdateAllowed,
      ];
}
