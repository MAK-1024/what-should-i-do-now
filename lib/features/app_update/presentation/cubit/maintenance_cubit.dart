import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/domain/repositories/app_update_repository.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_state.dart';

/// Tracks remote maintenance mode and force-update requirements from
/// `public.app_config` (`id = 1`) via startup check, app resume re-checks,
/// and Supabase Realtime updates.
@lazySingleton
class MaintenanceCubit extends Cubit<MaintenanceState> {
  MaintenanceCubit(this._repository) : super(const MaintenanceState());

  final AppUpdateRepository _repository;
  StreamSubscription<AppVersionConfig>? _realtimeSub;
  bool _initialized = false;

  void init() {
    if (_initialized) return;
    _initialized = true;
    unawaited(checkNow());
    _realtimeSub ??= _repository.watchAppConfig().listen(
      applyConfig,
      onError: (_) {
        // Fail-open: never lock out users if Realtime drops.
      },
    );
  }

  void applyCheckResult(AppUpdateCheckResult result) {
    if (isClosed) return;
    emit(
      MaintenanceState(
        isMaintenance: result.isMaintenance,
        isChecking: false,
        config: result.config ?? state.config,
        updateResult: result,
      ),
    );
  }

  void applyConfig(AppVersionConfig config) {
    if (isClosed) return;
    emit(
      state.copyWith(
        isMaintenance: config.isMaintenance,
        isChecking: false,
        config: config,
      ),
    );
    // When maintenance turns off live, re-evaluate force-update requirements.
    if (!config.isMaintenance) {
      unawaited(checkNow());
    }
  }

  Future<void> checkNow() async {
    if (isClosed) return;
    emit(state.copyWith(isChecking: true));
    final AppUpdateCheckResult result = await _repository.checkForUpdate();
    if (isClosed) return;

    emit(
      MaintenanceState(
        isMaintenance: result.isMaintenance,
        isChecking: false,
        config: result.config ?? state.config,
        updateResult: result,
      ),
    );
  }

  @override
  Future<void> close() async {
    await _realtimeSub?.cancel();
    return super.close();
  }
}
