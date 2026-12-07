import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:wsidappp/config/environment_config/legal_urls.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/external_link_launcher.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_tile.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_gradient_background.dart';

/// About the App screen presenting brand identity, live version metadata,
/// mission summary, external links, and open-source licenses.
class AboutAppPage extends StatefulWidget {
  const AboutAppPage({
    super.key,
    this.packageInfoFuture,
  });

  /// Optional override for deterministic widget testing.
  final Future<PackageInfo>? packageInfoFuture;

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  late final Future<PackageInfo> _packageInfoFuture =
      widget.packageInfoFuture ?? PackageInfo.fromPlatform();

  Future<void> _openUrl(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final errorText = context.l10n.couldNotOpenLink;
    final errorColor = context.colors.error;
    if (!await openExternalLink(url)) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(errorText), backgroundColor: errorColor),
      );
    }
  }

  void _openLicenses(PackageInfo? info) {
    final l10n = context.l10n;
    final String? versionLabel = info == null
        ? null
        : l10n.versionBuildBadge(info.version, info.buildNumber);
    showLicensePage(
      context: context,
      applicationName: l10n.aboutAppTitle,
      applicationVersion: versionLabel,
      applicationIcon: Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            AppAssets.appIcon,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Widget chevron = Icon(
      Icons.chevron_right,
      color: context.colors.onSurfaceVariant,
    );

    return WsidGradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: WsidAppBar.sub(title: l10n.aboutApp),
        body: SafeArea(
          child: FutureBuilder<PackageInfo>(
            future: _packageInfoFuture,
            builder: (
              BuildContext context,
              AsyncSnapshot<PackageInfo> snapshot,
            ) {
              final PackageInfo? info = snapshot.data;
              return SingleChildScrollView(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        _HeroHeaderCard(info: info),
                        const SizedBox(height: 20),
                        _MissionCard(
                          title: l10n.aboutMissionTitle,
                          body: l10n.aboutMissionBody,
                        ),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 4,
                            bottom: 8,
                          ),
                          child: Text(
                            l10n.aboutLinksTitle.toUpperCase(),
                            style: context.txt.labelMedium?.copyWith(
                              color: context.colors.primary,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                        WsidCardContainer(
                          padding: EdgeInsets.zero,
                          child: ClipRRect(
                            borderRadius: context.radius.card,
                            child: Column(
                              children: <Widget>[
                                SettingsTile(
                                  icon: Icons.star_outline_rounded,
                                  title: l10n.rateShareApp,
                                  subtitle: l10n.rateShareAppSubtitle,
                                  trailing: chevron,
                                  onTap: () => _openUrl(LegalUrls.webApp),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                                SettingsTile(
                                  icon: Icons.mail_outline_rounded,
                                  title: l10n.sendFeedback,
                                  subtitle: l10n.sendFeedbackSubtitle,
                                  trailing: chevron,
                                  onTap: () => _openUrl(LegalUrls.supportEmail),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                                SettingsTile(
                                  icon: Icons.privacy_tip_outlined,
                                  title: l10n.privacyPolicy,
                                  trailing: chevron,
                                  onTap: () =>
                                      _openUrl(LegalUrls.privacyPolicy),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                                SettingsTile(
                                  icon: Icons.description_outlined,
                                  title: l10n.termsOfService,
                                  trailing: chevron,
                                  onTap: () =>
                                      _openUrl(LegalUrls.termsOfService),
                                ),
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                ),
                                SettingsTile(
                                  icon: Icons.code_rounded,
                                  title: l10n.openSourceLicenses,
                                  trailing: chevron,
                                  onTap: () => _openLicenses(info),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          l10n.aboutCopyright,
                          textAlign: TextAlign.center,
                          style: context.typo.body.copyWith(
                            fontSize: 13,
                            color: context.brand.hintText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroHeaderCard extends StatelessWidget {
  const _HeroHeaderCard({required this.info});

  final PackageInfo? info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLight = context.isLightTheme;

    return WsidCardContainer(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 28, 20, 24),
      child: Column(
        children: <Widget>[
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.35),
                width: 1.5,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Image.asset(
                AppAssets.appIcon,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            l10n.aboutAppTitle,
            textAlign: TextAlign.center,
            style: context.typo.title1Bold.copyWith(
              color: context.brand.headlineText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.aboutAppTagline,
            textAlign: TextAlign.center,
            style: context.typo.body.copyWith(
              color: context.brand.hintText,
            ),
          ),
          if (info != null) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isLight
                    ? AppColors.green50
                    : context.colors.primaryContainer.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                l10n.versionBuildBadge(info!.version, info!.buildNumber),
                style: context.typo.body.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isLight ? AppColors.primary : context.brand.headlineText,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return WsidCardContainer(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.warning50,
                  borderRadius: context.radius.md,
                ),
                child: Image.asset(
                  AppAssets.mascotGreen,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: context.typo.title2Bold.copyWith(
                    color: context.brand.headlineText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            body,
            style: context.typo.body.copyWith(
              height: 1.55,
              color: context.brand.fieldValue,
            ),
          ),
        ],
      ),
    );
  }
}
