import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_cubit.dart';
import 'package:wsidappp/features/app_update/presentation/cubit/maintenance_state.dart';
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_gradient_background.dart';

/// Non-dismissible full-screen Maintenance Mode barrier (`PopScope(canPop: false)`).
class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({
    super.key,
    this.config,
    this.onRetry,
  });

  final AppVersionConfig? config;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String langCode = Localizations.localeOf(context).languageCode;
    final ColorScheme colors = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: WsidGradientBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  child: BlocBuilder<MaintenanceCubit, MaintenanceState>(
                    builder: (BuildContext context, MaintenanceState state) {
                      final AppVersionConfig? activeConfig =
                          state.config ?? config;
                      final String title =
                          activeConfig?.localizedMaintenanceTitle(langCode) ??
                              l10n.maintenanceDefaultTitle;
                      final String message =
                          activeConfig?.localizedMaintenanceMessage(langCode) ??
                              l10n.maintenanceDefaultMessage;

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Stack(
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: <Widget>[
                              FloatingMascot(
                                child: Image.asset(
                                  AppAssets.appIcon,
                                  width: 112,
                                  height: 112,
                                  fit: BoxFit.contain,
                                ),
                              ),
                              Positioned(
                                right: -6,
                                bottom: -6,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: colors.primaryContainer,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: colors.surface,
                                      width: 2.5,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.build_rounded,
                                    size: 18,
                                    color: colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                            ],
                          )
                              .animate()
                              .fadeIn(
                                duration: AppMotion.of(
                                  context,
                                  AppMotion.medium,
                                ),
                              )
                              .scale(
                                begin: const Offset(0.92, 0.92),
                                end: const Offset(1, 1),
                              ),
                          const SizedBox(height: 28),
                          WsidCardContainer(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  style: context.typo.h3Bold.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  style: context.typo.body.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 24),
                                WsidButton(
                                  key: const ValueKey<String>(
                                    'maintenance-try-again-btn',
                                  ),
                                  label: l10n.tryAgain,
                                  icon: Icons.refresh_rounded,
                                  isExpanded: true,
                                  size: WsidButtonSize.large,
                                  isLoading: state.isChecking,
                                  onPressed: state.isChecking
                                      ? null
                                      : () {
                                          if (onRetry != null) {
                                            onRetry!();
                                          } else {
                                            context
                                                .read<MaintenanceCubit>()
                                                .checkNow();
                                          }
                                        },
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
