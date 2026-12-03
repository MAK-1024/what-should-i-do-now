import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// Modal bottom sheet for selecting a mascot avatar (Figma `448:3900`).
class ChooseAvatarSheet extends StatefulWidget {
  const ChooseAvatarSheet({
    super.key,
    required this.initialAvatar,
  });

  final String initialAvatar;

  static Future<String?> show(
    BuildContext context, {
    required String initialAvatar,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (_) => ChooseAvatarSheet(initialAvatar: initialAvatar),
    );
  }

  @override
  State<ChooseAvatarSheet> createState() => _ChooseAvatarSheetState();
}

class _ChooseAvatarSheetState extends State<ChooseAvatarSheet> {
  late String _selectedAvatar = widget.initialAvatar;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bool isLight = context.isLightTheme;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: isLight ? Colors.white : context.colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x2E000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        36,
        16,
        MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.chooseYourAvatar,
                    textAlign: TextAlign.center,
                    style: context.typo.h3Bold.copyWith(
                      color: isLight
                          ? AppColors.green800
                          : context.brand.headlineText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l10n.customizeYourJourney,
                    textAlign: TextAlign.center,
                    style: context.typo.title2.copyWith(
                      color: isLight
                          ? AppColors.grey600
                          : context.brand.bodyText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      for (final String asset in AppAssets.avatarOptions)
                        _AvatarOptionTile(
                          assetPath: asset,
                          selected: asset == _selectedAvatar,
                          onTap: () => setState(() => _selectedAvatar = asset),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(_selectedAvatar),
              style: FilledButton.styleFrom(
                backgroundColor:
                    isLight ? AppColors.green500 : context.colors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: context.radius.lg,
                ),
                textStyle: context.typo.title1Bold,
              ),
              child: Text(l10n.saveChanges),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarOptionTile extends StatelessWidget {
  const _AvatarOptionTile({
    required this.assetPath,
    required this.selected,
    required this.onTap,
  });

  final String assetPath;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bool isLight = context.isLightTheme;
    final Color circleColor =
        isLight ? AppColors.green100 : context.colors.primaryContainer;
    final Color borderColor =
        isLight ? AppColors.green500 : context.colors.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 124,
        height: 124,
        decoration: BoxDecoration(
          color: circleColor,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: borderColor, width: 2) : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
