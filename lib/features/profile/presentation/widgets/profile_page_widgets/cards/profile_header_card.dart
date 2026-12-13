import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/features/auth/domain/entities/user_profile.dart';
import 'package:wsidappp/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:wsidappp/features/profile/presentation/pages/edit_profile_page.dart';
import 'package:wsidappp/shared/widgets/wsid_icon_button.dart';

/// Profile header card matching Figma node `550:4066` ("header").
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.profile,
    required this.isSaving,
  });

  final UserProfile profile;
  final bool isSaving;

  String _resolveAvatarAsset(BuildContext context) {
    final String? remoteAvatar = profile.avatarUrl?.trim();
    if (remoteAvatar != null && remoteAvatar.isNotEmpty) {
      return remoteAvatar;
    }
    try {
      return context.select<AppSettingsCubit, String>(
        (AppSettingsCubit cubit) => cubit.state.avatarAsset,
      );
    } catch (_) {
      return AppAssets.mascotGreen;
    }
  }

  String _resolveDisplayedName() {
    final String profileName = profile.displayName.trim();
    if (profileName.isNotEmpty && profileName.toLowerCase() != 'user') {
      return profileName;
    }
    try {
      final User? authUser = Supabase.instance.client.auth.currentUser;
      final Map<String, dynamic>? meta = authUser?.userMetadata;
      for (final Object? candidate in <Object?>[
        meta?['full_name'],
        meta?['name'],
        meta?['display_name'],
      ]) {
        final String? text = candidate?.toString().trim();
        if (text != null && text.isNotEmpty && text.toLowerCase() != 'user') {
          return text;
        }
      }
      final String? email = authUser?.email;
      if (email != null && email.contains('@')) {
        final String local = email.split('@').first.trim();
        if (local.isNotEmpty) return local;
      }
    } catch (_) {}
    return profileName.isNotEmpty ? profileName : 'User';
  }

  void _openEditProfile(BuildContext context) {
    final ProfileCubit profileCubit = context.read<ProfileCubit>();
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<ProfileCubit>.value(
          value: profileCubit,
          child: EditProfilePage(profile: profile),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLight = context.isLightTheme;
    final String avatarAsset = _resolveAvatarAsset(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      decoration: BoxDecoration(
        color: isLight ? AppColors.green50 : context.brand.cardFill,
        borderRadius: context.radius.card,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isLight
                  ? AppColors.green100
                  : context.colors.primaryContainer,
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            child: avatarAsset.startsWith('http')
                ? Image.network(
                    avatarAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Padding(
                      padding: const EdgeInsets.all(4),
                      child: Image.asset(
                        AppAssets.mascotGreen,
                        fit: BoxFit.contain,
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(4),
                    child: Image.asset(
                      avatarAsset,
                      fit: BoxFit.contain,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.menuWelcome,
                  style: context.typo.body.copyWith(
                    color: isLight ? AppColors.grey700 : context.brand.bodyText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _resolveDisplayedName(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.typo.title2Bold.copyWith(
                    color: isLight
                        ? AppColors.grey900
                        : context.brand.headlineText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          WsidIconButton(
            icon: Icons.edit_outlined,
            variant: WsidIconButtonVariant.ghost,
            size: WsidIconButtonSize.medium,
            foregroundColor:
                isLight ? AppColors.green500 : context.colors.primary,
            tooltip: l10n.editProfile,
            onPressed: isSaving ? null : () => _openEditProfile(context),
          ),
        ],
      ),
    );
  }
}
