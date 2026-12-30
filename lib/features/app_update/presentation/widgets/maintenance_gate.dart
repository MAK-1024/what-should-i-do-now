import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:upgrader/upgrader.dart';
import 'package:wsidappp/config/routes/app_router.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_cubit.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_state.dart';
import 'package:wsidappp/features/app_update/presentation/pages/maintenance_screen.dart';
import 'package:wsidappp/features/app_update/presentation/widgets/daoob_upgrader_messages.dart';

/// Wraps the root router child and enforces:
/// 1. Maintenance Mode (`MaintenanceScreen`) if `public.app_config.is_maintenance` is `true`.
/// 2. Automatic store-based update prompt (`UpgradeAlert`) on Android & iOS
///    via `upgrader` when NOT in maintenance mode (skipped on Web).
class MaintenanceGate extends StatefulWidget {
  const MaintenanceGate({super.key, required this.child});

  final Widget child;

  @override
  State<MaintenanceGate> createState() => _MaintenanceGateState();
}

class _MaintenanceGateState extends State<MaintenanceGate>
    with WidgetsBindingObserver {
  String? _lastLangCode;
  Upgrader? _upgrader;

  Upgrader _getUpgrader(String langCode) {
    if (_upgrader != null && _lastLangCode == langCode) {
      return _upgrader!;
    }
    _lastLangCode = langCode;
    _upgrader = Upgrader(
      languageCode: langCode,
      messages: DaoobUpgraderMessages(code: langCode),
    );
    return _upgrader!;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<MaintenanceCubit>().checkNow();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String langCode = Localizations.localeOf(context).languageCode;

    return BlocBuilder<MaintenanceCubit, MaintenanceState>(
      buildWhen: (MaintenanceState prev, MaintenanceState next) =>
          prev.isMaintenance != next.isMaintenance ||
          prev.config != next.config,
      builder: (BuildContext context, MaintenanceState state) {
        if (state.isMaintenance) {
          return MaintenanceScreen(config: state.config);
        }

        if (kIsWeb) {
          return widget.child;
        }

        return UpgradeAlert(
          showIgnore: false,
          showLater: false,
          navigatorKey: appRouter.routerDelegate.navigatorKey,
          upgrader: _getUpgrader(langCode),
          child: widget.child,
        );
      },
    );
  }
}
