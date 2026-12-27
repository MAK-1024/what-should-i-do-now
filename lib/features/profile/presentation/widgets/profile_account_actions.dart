import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/external_link_launcher.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/dialogs/confirm_action_dialog.dart';

/// Shared about / legal / logout flows used by profile and the side menu.
abstract final class ProfileAccountActions {
  static void showAbout(BuildContext context) {
    context.push(RouteList.about);
  }

  static Future<void> openLegalPage(BuildContext context, String url) async {
    final String errorText = context.l10n.couldNotOpenLink;
    if (!await openExternalLink(url) && context.mounted) {
      WsidSnackBar.showError(context, errorText);
    }
  }

  static Future<void> logOut(BuildContext context) async {
    final AuthCubit authCubit = context.read<AuthCubit>();
    final bool confirmed = await ConfirmActionDialog.showLogout(context);
    if (confirmed) await authCubit.signOut();
  }
}