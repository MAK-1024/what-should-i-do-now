import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// Checks Google Play for available app updates on Android and triggers the
/// immediate update flow only when requested by the user.
///
/// Fails silently on Web, non-Android platforms, debug/sideloaded builds,
/// emulators, and offline devices so startup is never blocked.
class PlayStoreInAppUpdateService {
  PlayStoreInAppUpdateService._();

  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.moukhtar.wsidappp';

  /// Checks whether a Play Store update is available on Android without
  /// triggering the system update overlay automatically.
  static Future<AppUpdateInfo?> checkAvailability({
    bool? isWebOverride,
    TargetPlatform? platformOverride,
    Future<AppUpdateInfo> Function()? checkForUpdate,
  }) async {
    final bool isWeb = isWebOverride ?? kIsWeb;
    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    if (isWeb || platform != TargetPlatform.android) {
      return null;
    }

    try {
      final AppUpdateInfo info =
          await (checkForUpdate ?? InAppUpdate.checkForUpdate)();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        return info;
      }
      return null;
    } catch (e) {
      debugPrint('PlayStoreInAppUpdateService.checkAvailability skipped: $e');
      return null;
    }
  }

  /// Triggers the Play Store immediate update flow when the user taps
  /// Update Now. Returns `false` if unavailable or if an error occurs so the
  /// caller can fall back to opening the Play Store URL externally.
  static Future<bool> performImmediateUpdate({
    bool? isWebOverride,
    TargetPlatform? platformOverride,
    Future<AppUpdateResult> Function()? performImmediateUpdate,
  }) async {
    final bool isWeb = isWebOverride ?? kIsWeb;
    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    if (isWeb || platform != TargetPlatform.android) {
      return false;
    }

    try {
      final AppUpdateResult result =
          await (performImmediateUpdate ?? InAppUpdate.performImmediateUpdate)();
      return result == AppUpdateResult.success;
    } catch (e) {
      debugPrint(
        'PlayStoreInAppUpdateService.performImmediateUpdate fallback: $e',
      );
      return false;
    }
  }
}
