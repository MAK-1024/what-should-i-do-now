import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/services/notification_service.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_card.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_tile.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';

/// Settings card for customizable local Daily Habit (1001) and Journal (1002)
/// reminders with toggle, time picker, and optional custom message.
class NotificationsSettingsCard extends StatefulWidget {
  const NotificationsSettingsCard({super.key});

  @override
  State<NotificationsSettingsCard> createState() =>
      _NotificationsSettingsCardState();
}

class _NotificationsSettingsCardState extends State<NotificationsSettingsCard>
    with WidgetsBindingObserver {
  late final TextEditingController _dailyMsgController;
  late final TextEditingController _journalMsgController;

  @override
  void initState() {
    super.initState();
    final AppSettingsState initial = context.read<AppSettingsCubit>().state;
    _dailyMsgController =
        TextEditingController(text: initial.dailyCustomMessage);
    _journalMsgController =
        TextEditingController(text: initial.journalCustomMessage);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppSettingsCubit>().syncWithSystemPermissions();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AppSettingsCubit>().syncWithSystemPermissions();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _dailyMsgController.dispose();
    _journalMsgController.dispose();
    super.dispose();
  }

  String _formatTime(int hour, int minute) {
    final int h = hour % 12 == 0 ? 12 : hour % 12;
    final String period = hour >= 12 ? 'PM' : 'AM';
    return '${h.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AppSettingsCubit cubit = context.read<AppSettingsCubit>();
    final AppSettingsState settings = context.watch<AppSettingsCubit>().state;

    return SettingsCard(
      title: l10n.notificationsSectionTitle,
      children: <Widget>[
        _ReminderSection(
          switchKey: const ValueKey<String>('settings-daily-reminder-switch'),
          icon: Icons.notifications_active_outlined,
          title: l10n.dailyReminderTitle,
          defaultHint: l10n.dailyReminderDefaultMsg,
          enabled: settings.notificationsEnabled,
          timeLabel: _formatTime(
            settings.reminderHour,
            settings.reminderMinute,
          ),
          controller: _dailyMsgController,
          onToggle: cubit.toggleNotifications,
          onPickTime: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: settings.reminderHour,
                minute: settings.reminderMinute,
              ),
            );
            if (picked != null && context.mounted) {
              await cubit.updateReminderTime(picked.hour, picked.minute);
              if (context.mounted) {
                WsidSnackBar.showSuccess(
                  context,
                  '${l10n.dailyReminderTitle}: ${_formatTime(picked.hour, picked.minute)}',
                );
              }
            }
          },
          onSaveMessage: (String value) async {
            await cubit.updateDailyCustomMessage(value);
            if (context.mounted) {
              FocusScope.of(context).unfocus();
              WsidSnackBar.showSuccess(context, l10n.reminderSavedSuccess);
            }
          },
          onTest: () => getIt<NotificationService>().showTestNotification(
            id: NotificationService.dailyReminderId,
            title: l10n.dailyReminderTitle,
            body: settings.dailyCustomMessage.trim().isNotEmpty
                ? settings.dailyCustomMessage.trim()
                : l10n.dailyReminderDefaultMsg,
            payload: 'route:home',
          ),
        ),
        _ReminderSection(
          switchKey: const ValueKey<String>('settings-journal-reminder-switch'),
          icon: Icons.menu_book_outlined,
          title: l10n.journalReminderTitle,
          defaultHint: l10n.journalReminderDefaultMsg,
          enabled: settings.journalReminderEnabled,
          timeLabel: _formatTime(
            settings.journalReminderHour,
            settings.journalReminderMinute,
          ),
          controller: _journalMsgController,
          onToggle: cubit.toggleJournalReminder,
          onPickTime: () async {
            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(
                hour: settings.journalReminderHour,
                minute: settings.journalReminderMinute,
              ),
            );
            if (picked != null && context.mounted) {
              await cubit.updateJournalReminderTime(picked.hour, picked.minute);
              if (context.mounted) {
                WsidSnackBar.showSuccess(
                  context,
                  '${l10n.journalReminderTitle}: ${_formatTime(picked.hour, picked.minute)}',
                );
              }
            }
          },
          onSaveMessage: (String value) async {
            await cubit.updateJournalCustomMessage(value);
            if (context.mounted) {
              FocusScope.of(context).unfocus();
              WsidSnackBar.showSuccess(context, l10n.reminderSavedSuccess);
            }
          },
          onTest: () => getIt<NotificationService>().showTestNotification(
            id: NotificationService.journalReminderId,
            title: l10n.journalReminderTitle,
            body: settings.journalCustomMessage.trim().isNotEmpty
                ? settings.journalCustomMessage.trim()
                : l10n.journalReminderDefaultMsg,
            payload: 'route:journal',
          ),
        ),
      ],
    );
  }
}

class _ReminderSection extends StatelessWidget {
  const _ReminderSection({
    required this.switchKey,
    required this.icon,
    required this.title,
    required this.defaultHint,
    required this.enabled,
    required this.timeLabel,
    required this.controller,
    required this.onToggle,
    required this.onPickTime,
    required this.onSaveMessage,
    required this.onTest,
  });

  final Key switchKey;
  final IconData icon;
  final String title;
  final String defaultHint;
  final bool enabled;
  final String timeLabel;
  final TextEditingController controller;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;
  final ValueChanged<String> onSaveMessage;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ColorScheme colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SettingsTile(
          icon: icon,
          title: title,
          subtitle: enabled ? timeLabel : l10n.notificationsSubtitle,
          onTap: () => onToggle(!enabled),
          trailing: Switch(
            key: switchKey,
            value: enabled,
            onChanged: onToggle,
          ),
        ),
        if (enabled) ...<Widget>[
          SettingsTile(
            icon: Icons.access_time_outlined,
            title: l10n.reminderTime,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: title,
                  onPressed: onTest,
                  icon: Icon(
                    Icons.send_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: context.radius.full,
                  ),
                  child: Text(
                    timeLabel,
                    style: context.txt.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            onTap: onPickTime,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: TextField(
              controller: controller,
              textInputAction: TextInputAction.done,
              onSubmitted: onSaveMessage,
              style: context.typo.body.copyWith(color: colors.onSurface),
              decoration: InputDecoration(
                labelText: l10n.customMessageLabel,
                hintText: defaultHint,
                isDense: true,
                suffixIcon: IconButton(
                  tooltip: l10n.save,
                  icon: Icon(
                    Icons.check_circle_outline_rounded,
                    color: colors.primary,
                  ),
                  onPressed: () => onSaveMessage(controller.text),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
