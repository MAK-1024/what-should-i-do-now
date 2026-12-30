import 'package:equatable/equatable.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';

class MaintenanceState extends Equatable {
  const MaintenanceState({
    this.isMaintenance = false,
    this.isChecking = false,
    this.config,
    this.updateResult,
  });

  final bool isMaintenance;
  final bool isChecking;
  final AppVersionConfig? config;
  final AppUpdateCheckResult? updateResult;

  MaintenanceState copyWith({
    bool? isMaintenance,
    bool? isChecking,
    AppVersionConfig? config,
    AppUpdateCheckResult? updateResult,
  }) {
    return MaintenanceState(
      isMaintenance: isMaintenance ?? this.isMaintenance,
      isChecking: isChecking ?? this.isChecking,
      config: config ?? this.config,
      updateResult: updateResult ?? this.updateResult,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        isMaintenance,
        isChecking,
        config,
        updateResult,
      ];
}
