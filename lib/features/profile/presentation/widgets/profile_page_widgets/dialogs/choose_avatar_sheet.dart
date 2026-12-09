import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';

/// Result returned by [ChooseAvatarSheet.show]: either a preset mascot
/// [assetPath] or custom image [customBytes] picked from the user's gallery.
class AvatarSelection {
  const AvatarSelection({this.assetPath, this.customBytes});

  final String? assetPath;
  final Uint8List? customBytes;
}

/// Modal bottom sheet for selecting a mascot avatar or uploading a photo.
class ChooseAvatarSheet extends StatefulWidget {
  const ChooseAvatarSheet({
    super.key,
    required this.initialAvatar,
  });

  final String initialAvatar;

  static Future<AvatarSelection?> show(
    BuildContext context, {
    required String initialAvatar,
  }) {
    return showModalBottomSheet<AvatarSelection>(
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
  Uint8List? _customBytes;

  Future<void> _pickFromGallery() async {
    final ImagePicker picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (file == null) return;
    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) return;
    setState(() => _customBytes = bytes);
  }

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
                  const SizedBox(height: 20),
                  OutlinedButton.icon(
                    onPressed: _pickFromGallery,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l10n.chooseFromGallery),
                    style: OutlinedButton.styleFrom(
                      foregroundColor:
                          isLight ? AppColors.green700 : context.colors.primary,
                      side: BorderSide(
                        color: isLight
                            ? AppColors.green500
                            : context.colors.primary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: context.radius.lg,
                      ),
                    ),
                  ),
                  if (_customBytes != null) ...<Widget>[
                    const SizedBox(height: 16),
                    Container(
                      width: 104,
                      height: 104,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isLight
                              ? AppColors.green500
                              : context.colors.primary,
                          width: 2,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.memory(
                        _customBytes!,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      for (final String asset in AppAssets.avatarOptions)
                        _AvatarOptionTile(
                          assetPath: asset,
                          selected:
                              _customBytes == null && asset == _selectedAvatar,
                          onTap: () => setState(() {
                            _customBytes = null;
                            _selectedAvatar = asset;
                          }),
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
              onPressed: () => Navigator.of(context).pop(
                AvatarSelection(
                  assetPath: _customBytes == null ? _selectedAvatar : null,
                  customBytes: _customBytes,
                ),
              ),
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
