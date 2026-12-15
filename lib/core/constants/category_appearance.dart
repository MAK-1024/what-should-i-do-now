import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';

/// Figma color swatch + icon presets for categories (`332:1566`, `337:1912`).
class CategoryColorOption {
  const CategoryColorOption({
    required this.storageHex,
    required this.swatchColor,
    required this.iconCircleColor,
    required this.foregroundColor,
    this.selectedRingColor,
  });

  final String storageHex;
  final Color swatchColor;
  final Color iconCircleColor;
  final Color foregroundColor;
  final Color? selectedRingColor;
}

class CategoryIconOption {
  const CategoryIconOption({required this.key, required this.icon});

  final String key;
  final IconData icon;
}

abstract final class CategoryAppearance {
  static const List<CategoryColorOption> colors = <CategoryColorOption>[
    CategoryColorOption(
      storageHex: '#FF8A80',
      swatchColor: Color(0xFFFF8A80),
      iconCircleColor: Color(0xFFFFB4AE),
      foregroundColor: Color(0xFFC62828),
      selectedRingColor: Color(0xFFC62828),
    ),
    CategoryColorOption(
      storageHex: '#FFB6AD',
      swatchColor: Color(0xFFFFB6AD),
      iconCircleColor: Color(0xFFFFCEC8),
      foregroundColor: AppColors.error700,
    ),
    CategoryColorOption(
      storageHex: '#ECDD9E',
      swatchColor: Color(0xFFECDD9E),
      iconCircleColor: Color(0xFFF2E8BE),
      foregroundColor: AppColors.warning700,
    ),
    CategoryColorOption(
      storageHex: '#A6E8BB',
      swatchColor: Color(0xFFA6E8BB),
      iconCircleColor: Color(0xFFC3EFD1),
      foregroundColor: Color(0xFF2B914D),
    ),
    CategoryColorOption(
      storageHex: '#B4C9BD',
      swatchColor: Color(0xFFB4C9BD),
      iconCircleColor: Color(0xFFCCDAD2),
      foregroundColor: AppColors.green700,
    ),
    CategoryColorOption(
      storageHex: '#B4D0FB',
      swatchColor: Color(0xFFB4D0FB),
      iconCircleColor: Color(0xFFCCDFFD),
      foregroundColor: Color(0xFF2563EB),
    ),
    CategoryColorOption(
      storageHex: '#AFC7D5',
      swatchColor: Color(0xFFAFC7D5),
      iconCircleColor: Color(0xFFC9D9E3),
      foregroundColor: Color(0xFF395E74),
      selectedRingColor: Color(0xFF395E74),
    ),
  ];

  static const List<CategoryIconOption> icons = <CategoryIconOption>[
    CategoryIconOption(key: 'heart', icon: Icons.favorite_border),
    CategoryIconOption(key: 'work', icon: Icons.work_outline),
    CategoryIconOption(key: 'study', icon: Icons.bookmark_border),
    CategoryIconOption(key: 'home', icon: Icons.home_outlined),
    CategoryIconOption(key: 'fitness', icon: Icons.show_chart),
    CategoryIconOption(key: 'social', icon: Icons.groups_outlined),
    CategoryIconOption(key: 'finance', icon: Icons.account_balance_wallet_outlined),
    CategoryIconOption(key: 'hobbies', icon: Icons.palette_outlined),
    CategoryIconOption(key: 'music', icon: Icons.music_note_outlined),
    CategoryIconOption(key: 'youtube', icon: Icons.play_circle_outline),
    CategoryIconOption(key: 'photo', icon: Icons.photo_camera_outlined),
    CategoryIconOption(key: 'daytime', icon: Icons.light_mode_outlined),
    CategoryIconOption(key: 'coffee', icon: Icons.coffee_outlined),
  ];

  static CategoryColorOption colorForHex(String? hex) {
    if (hex == null || hex.isEmpty) return colors.first;
    final normalized = hex.toUpperCase();
    for (final CategoryColorOption option in colors) {
      if (option.storageHex.toUpperCase() == normalized) return option;
    }
    final Color? parsed = AppColors.parseHexColor(hex);
    return CategoryColorOption(
      storageHex: hex,
      swatchColor: parsed ?? colors.first.swatchColor,
      iconCircleColor:
          parsed?.withValues(alpha: 0.35) ?? colors.first.iconCircleColor,
      foregroundColor: parsed ?? colors.first.foregroundColor,
    );
  }

  static CategoryIconOption iconForKey(String? key) {
    if (key == null || key.isEmpty) return icons[7];
    final String normalized = switch (key) {
      'favorite' => 'heart',
      'school' => 'study',
      'person' => 'social',
      _ => key,
    };
    for (final CategoryIconOption option in icons) {
      if (option.key == normalized) return option;
    }
    return icons.first;
  }
}