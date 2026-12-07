import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/update_password_card.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/dialogs/choose_avatar_sheet.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Edit profile subscreen matching Figma node `430:3678`.
class EditProfilePage extends StatefulWidget {
  const EditProfilePage({
    super.key,
    required this.profile,
    this.showPasswordSection,
  });

  final UserProfile profile;
  final bool? showPasswordSection;

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController = TextEditingController(
    text: widget.profile.displayName,
  );
  late final TextEditingController _emailController = TextEditingController(
    text: _resolveUserEmail(),
  );

  late String _selectedAvatar;
  bool _avatarInitialized = false;
  bool _isSaving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_avatarInitialized) {
      _selectedAvatar = _readAvatarFromSettings(context);
      _avatarInitialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  static String _resolveUserEmail() {
    try {
      if (getIt.isRegistered<SupabaseClient>()) {
        return getIt<SupabaseClient>().auth.currentUser?.email ?? '';
      }
    } catch (_) {
      // Fallback for isolated widget tests without Supabase registered.
    }
    return '';
  }

  static bool _isEmailProvider() {
    try {
      if (getIt.isRegistered<SupabaseClient>()) {
        final User? user = getIt<SupabaseClient>().auth.currentUser;
        if (user == null) return false;
        return user.appMetadata['provider'] == 'email';
      }
    } catch (_) {
      // Fallback for isolated widget tests without Supabase registered.
    }
    return false;
  }

  static String _readAvatarFromSettings(BuildContext context) {
    try {
      return context.read<AppSettingsCubit>().state.avatarAsset;
    } catch (_) {
      return AppAssets.mascotGreen;
    }
  }

  Future<void> _openAvatarSheet() async {
    final String? chosen = await ChooseAvatarSheet.show(
      context,
      initialAvatar: _selectedAvatar,
    );
    if (chosen != null && mounted) {
      setState(() => _selectedAvatar = chosen);
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final String trimmedName = _nameController.text.trim();
    final l10n = context.l10n;
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    try {
      await context.read<AppSettingsCubit>().setAvatarAsset(_selectedAvatar);
    } catch (_) {
      // AppSettingsCubit may not be provided in isolated widget tests.
    }

    bool ok = true;
    if (trimmedName != widget.profile.displayName) {
      ok = await context.read<ProfileCubit>().updateDisplayName(trimmedName);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileUpdated)));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLight = context.isLightTheme;

    return Scaffold(
      backgroundColor: context.brand.pageBackground,
      appBar: WsidAppBar.sub(title: l10n.profile),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: context.brand.cardFill,
          border: Border(top: BorderSide(color: context.brand.cardBorder)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSaving ? null : _saveChanges,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      isLight ? AppColors.green500 : context.brand.primaryAction,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: context.radius.lg,
                  ),
                  textStyle: context.typo.title1Bold,
                ),
                child: _isSaving
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.saveChanges),
              ),
            ),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: <Widget>[
            _EditProfileHeaderCard(
              displayName: widget.profile.displayName,
              avatarAsset: _selectedAvatar,
              onEditAvatar: _openAvatarSheet,
            ),
            const SizedBox(height: 20),
            WsidTextField(
              controller: _nameController,
              label: l10n.nameLabel,
              hintText: l10n.enterYourName,
              prefixIcon: Icons.person_outline,
              prefixIconColor: context.brand.fieldLabel,
              textInputAction: TextInputAction.done,
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return l10n.nameCannotBeEmpty;
                if (trimmed.length < 2) return l10n.nameTooShort;
                return null;
              },
            ),
            const SizedBox(height: 20),
            WsidTextField(
              controller: _emailController,
              label: l10n.emailLabel,
              hintText: l10n.emailFieldPlaceholder,
              prefixIcon: Icons.person_outline,
              prefixIconColor: context.brand.fieldLabel,
              readOnly: true,
              isRequired: true,
            ),
            if (widget.showPasswordSection ?? _isEmailProvider()) ...<Widget>[
              const SizedBox(height: 24),
              const UpdatePasswordCard(),
            ],
          ],
        ),
      ),
    );
  }
}

class _EditProfileHeaderCard extends StatelessWidget {
  const _EditProfileHeaderCard({
    required this.displayName,
    required this.avatarAsset,
    required this.onEditAvatar,
  });

  final String displayName;
  final String avatarAsset;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    final bool isLight = context.isLightTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: isLight ? AppColors.green50 : context.brand.cardFill,
        borderRadius: context.radius.card,
      ),
      child: Column(
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 124,
                height: 124,
                decoration: BoxDecoration(
                  color: isLight
                      ? AppColors.green100
                      : context.colors.primaryContainer,
                  shape: BoxShape.circle,
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Image.asset(
                    avatarAsset,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              PositionedDirectional(
                end: -4,
                bottom: 0,
                child: WsidIconButton(
                  icon: Icons.edit_outlined,
                  variant: WsidIconButtonVariant.outlined,
                  size: WsidIconButtonSize.medium,
                  borderRadius: context.radius.md,
                  tooltip: context.l10n.chooseYourAvatar,
                  onPressed: onEditAvatar,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.typo.title2Bold.copyWith(
              color: isLight ? AppColors.grey900 : context.brand.headlineText,
            ),
          ),
        ],
      ),
    );
  }
}
