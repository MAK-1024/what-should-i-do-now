import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_card.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/shared/settings_tile.dart';

/// Notifications, theme and language preferences bound to the global
/// [AppSettingsCubit] so changes apply app-wide immediately.
class PreferencesCard extends StatefulWidget {
  const PreferencesCard({super.key});

  @override
  State<PreferencesCard> createState() => _PreferencesCardState();
}

class _PreferencesCardState extends State<PreferencesCard>
    with WidgetsBindingObserver {
  /// Language names are shown in their native script regardless of locale.
  static const Map<String, String> _nativeLanguageNames = <String, String>{
    'en': 'English',
    'ar': 'العربية',
    'it': 'Italiano',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppSettingsCubit>().syncWithSystemPermissions();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<AppSettingsCubit>().syncWithSystemPermissions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final AppSettingsCubit settingsCubit = context.read<AppSettingsCubit>();
    final AppSettingsState settings = context.watch<AppSettingsCubit>().state;

    return SettingsCard(
      title: l10n.preferences,
      children: <Widget>[
        _SelectorTile(
          icon: Icons.palette_outlined,
          title: l10n.theme,
          selector: SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: <ButtonSegment<ThemeMode>>[
              ButtonSegment<ThemeMode>(
                value: ThemeMode.system,
                icon: const Icon(Icons.brightness_auto_outlined),
                label: Text(l10n.themeSystem),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.light,
                icon: const Icon(Icons.light_mode_outlined),
                label: Text(l10n.themeLight),
              ),
              ButtonSegment<ThemeMode>(
                value: ThemeMode.dark,
                icon: const Icon(Icons.dark_mode_outlined),
                label: Text(l10n.themeDark),
              ),
            ],
            selected: <ThemeMode>{settings.themeMode},
            onSelectionChanged: (Set<ThemeMode> selection) =>
                settingsCubit.setThemeMode(selection.first),
          ),
        ),
        _SelectorTile(
          icon: Icons.translate,
          title: l10n.language,
          selector: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: <ButtonSegment<String>>[
              ButtonSegment<String>(
                value: 'system',
                label: Text(l10n.systemDefault),
              ),
              for (final MapEntry<String, String> entry
                  in _nativeLanguageNames.entries)
                ButtonSegment<String>(
                  value: entry.key,
                  label: Text(entry.value),
                ),
            ],
            selected: <String>{settings.locale?.languageCode ?? 'system'},
            onSelectionChanged: (Set<String> selection) =>
                settingsCubit.setLanguage(selection.first),
          ),
        ),
      ],
    );
  }
}

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.icon,
    required this.title,
    required this.selector,
  });

  final IconData icon;
  final String title;
  final Widget selector;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          SettingsTile(icon: icon, title: title),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButtonTheme(
              data: SegmentedButtonThemeData(
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: context.colors.primaryContainer,
                  selectedForegroundColor: context.colors.primary,
                  side: BorderSide(color: context.colors.outlineVariant),
                ),
              ),
              child: selector,
            ),
          ),
        ],
      ),
    );
  }
}
