import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/notifications_settings_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

/// Dedicated Settings screen for Daily Habit (1001) and Journal (1002)
/// local notifications.
class NotificationsSettingsPage extends StatelessWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: context.brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.notificationsSectionTitle),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: const <Widget>[
                NotificationsSettingsCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
