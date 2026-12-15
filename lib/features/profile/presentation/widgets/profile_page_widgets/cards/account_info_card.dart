import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wsidappp/config/environment_config/legal_urls.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_account_actions.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/dialogs/confirm_action_dialog.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_card.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_tile.dart';

/// About, Log Out and Delete Account actions.
class AccountInfoCard extends StatefulWidget {
  const AccountInfoCard({super.key, required this.isBusy});

  final bool isBusy;

  @override
  State<AccountInfoCard> createState() => _AccountInfoCardState();
}

class _AccountInfoCardState extends State<AccountInfoCard> {
  bool _isLoggingOut = false;

  bool _isAuthLoading(BuildContext context) {
    try {
      return context.watch<AuthCubit>().state.maybeWhen(
            loading: () => true,
            orElse: () => false,
          );
    } catch (_) {
      return false;
    }
  }

  Future<void> _logOut(BuildContext context) async {
    final AuthCubit authCubit = context.read<AuthCubit>();
    final bool confirmed = await ConfirmActionDialog.showLogout(context);
    if (!confirmed || !mounted) return;
    setState(() => _isLoggingOut = true);
    try {
      await authCubit.signOut();
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l10n = context.l10n;
    final ProfileCubit profileCubit = context.read<ProfileCubit>();
    final bool confirmed = await ConfirmActionDialog.show(
      context,
      title: l10n.deleteAccount,
      message: l10n.deleteAccountConfirm,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );
    if (confirmed) await profileCubit.deleteAccount();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLoggingOut = _isLoggingOut || _isAuthLoading(context);
    final bool disableActions = widget.isBusy || isLoggingOut;
    final Widget chevron = Icon(
      Icons.chevron_right,
      color: context.colors.onSurfaceVariant,
    );
    final Widget openInNew = Icon(
      Icons.open_in_new,
      size: 20,
      color: context.colors.onSurfaceVariant,
    );

    return SettingsCard(
      title: l10n.accountAndInfo,
      children: <Widget>[
        SettingsTile(
          icon: Icons.info_outline,
          title: l10n.aboutApp,
          trailing: chevron,
          onTap: () => context.push(RouteList.about),
        ),
        SettingsTile(
          icon: Icons.privacy_tip_outlined,
          title: l10n.privacyPolicy,
          trailing: openInNew,
          onTap: () =>
              ProfileAccountActions.openLegalPage(context, LegalUrls.privacyPolicy),
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          title: l10n.termsOfService,
          trailing: openInNew,
          onTap: () =>
              ProfileAccountActions.openLegalPage(context, LegalUrls.termsOfService),
        ),
        SettingsTile(
          key: const ValueKey<String>('profile-logout-tile'),
          icon: Icons.logout,
          title: l10n.logOut,
          trailing: isLoggingOut
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : chevron,
          onTap: disableActions ? null : () => _logOut(context),
        ),
        SettingsTile(
          icon: Icons.delete_forever_outlined,
          title: l10n.deleteAccount,
          subtitle: l10n.deleteAccountSubtitle,
          isDestructive: true,
          onTap: disableActions ? null : () => _deleteAccount(context),
        ),
      ],
    );
  }
}
