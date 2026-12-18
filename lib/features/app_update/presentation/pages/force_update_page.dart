import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/app_update/data/services/play_store_in_app_update_service.dart';
import 'package:wsidappp/features/app_update/domain/entities/app_version_config.dart';
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_gradient_background.dart';

/// Non-dismissible screen blocking app entry when a mandatory update is required.
class ForceUpdatePage extends StatelessWidget {
  const ForceUpdatePage({
    super.key,
    required this.currentVersion,
    required this.config,
    this.isPlayStoreUpdateAvailable = false,
    this.immediateUpdateAllowed = false,
    this.onPerformImmediateUpdate,
    this.onLaunchStoreUrl,
  });

  final String currentVersion;
  final AppVersionConfig config;
  final bool isPlayStoreUpdateAvailable;
  final bool immediateUpdateAllowed;

  /// Optional test hook overriding `PlayStoreInAppUpdateService.performImmediateUpdate`.
  final Future<bool> Function()? onPerformImmediateUpdate;

  /// Optional test hook overriding `launchUrl`.
  final Future<bool> Function(Uri uri)? onLaunchStoreUrl;

  String? resolveStoreUrl({TargetPlatform? platformOverride, bool? isWebOverride}) {
    final bool isWeb = isWebOverride ?? kIsWeb;
    if (isWeb) return config.webAppUrl;

    final TargetPlatform platform = platformOverride ?? defaultTargetPlatform;
    return switch (platform) {
      TargetPlatform.android =>
        config.androidStoreUrl ??
            PlayStoreInAppUpdateService.playStoreUrl,
      TargetPlatform.iOS => config.iosStoreUrl ?? config.webAppUrl,
      _ => config.webAppUrl ?? config.androidStoreUrl ?? config.iosStoreUrl,
    };
  }

  Future<void> _openStore(BuildContext context) async {
    if (isPlayStoreUpdateAvailable && immediateUpdateAllowed) {
      final bool started = await (onPerformImmediateUpdate != null
          ? onPerformImmediateUpdate!()
          : PlayStoreInAppUpdateService.performImmediateUpdate());
      if (started) return;
    }

    final String? rawUrl = resolveStoreUrl();
    if (rawUrl == null || rawUrl.isEmpty) return;

    final Uri? uri = Uri.tryParse(rawUrl);
    if (uri == null) return;

    if (onLaunchStoreUrl != null) {
      await onLaunchStoreUrl!(uri);
      return;
    }

    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final brand = context.brand;
    final bool isLight = context.isLightTheme;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: WsidGradientBackground(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: WsidCardContainer(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      24,
                      32,
                      24,
                      28,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        FloatingMascot(
                          child: Image.asset(
                            AppAssets.mascotForceUpdate,
                            width: 170,
                            height: 170,
                            fit: BoxFit.contain,
                          )
                              .animate()
                              .fadeIn(
                                duration:
                                    AppMotion.of(context, AppMotion.medium),
                              )
                              .scaleXY(
                                begin: 0.9,
                                duration:
                                    AppMotion.of(context, AppMotion.medium),
                                curve: AppMotion.emphasized,
                              ),
                        ),
                        const SizedBox(height: 20),

                        // Version badge (current -> latest)
                        if (config.latestVersion.isNotEmpty) ...<Widget>[
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isLight
                                  ? const Color(0xFFFFF8E6)
                                  : AppColors.accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Text(
                              l10n.versionTransitionLabel(
                                currentVersion.isEmpty ? '1.0.0' : currentVersion,
                                config.latestVersion,
                              ),
                              style: context.typo.bodyBold.copyWith(
                                fontSize: 12.5,
                                color: isLight
                                    ? const Color(0xFF8A5A00)
                                    : const Color(0xFFFDE68A),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        Text(
                          l10n.forceUpdateTitle,
                          textAlign: TextAlign.center,
                          style: context.typo.h3Bold.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: isLight
                                ? context.colors.primary
                                : brand.headlineText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                          ),
                          child: Text(
                            l10n.forceUpdateSubtitle,
                            textAlign: TextAlign.center,
                            style: context.screenSubtitleStyle.copyWith(
                              fontSize: 14.5,
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        WsidButton(
                          onPressed: () => _openStore(context),
                          label: l10n.updateNowButton,
                          icon: Icons.system_update_rounded,
                          isExpanded: true,
                          size: WsidButtonSize.large,
                        ),
                      ],
                    ),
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
