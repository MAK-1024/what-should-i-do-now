import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';

/// Contract for checking whether the installed app version must be updated.
///
/// Implementations must fail open (return `isUpdateRequired: false`) on
/// network errors or timeouts so offline usage is never blocked.
abstract interface class AppUpdateRepository {
  Future<AppUpdateCheckResult> checkForUpdate();
}
