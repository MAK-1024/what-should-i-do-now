import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';

/// A single bottom-bar destination used by the app shell's notched bar.
class ShellNavItem extends StatelessWidget {
  const ShellNavItem({
    super.key,
    this.icon,
    this.selectedIcon,
    this.svgAsset,
    required this.label,
    required this.selected,
    required this.onTap,
  }) : assert(
          svgAsset != null || (icon != null && selectedIcon != null),
          'Provide either svgAsset or both icon and selectedIcon.',
        );

  final IconData? icon;
  final IconData? selectedIcon;
  final String? svgAsset;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color =
        selected ? context.colors.primary : context.colors.onSurfaceVariant;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        child: InkResponse(
          onTap: onTap,
          radius: 32,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 56,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (svgAsset != null)
                    SvgPicture.asset(
                      svgAsset!,
                      width: 24,
                      height: 24,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    )
                  else
                    Icon(selected ? selectedIcon : icon, color: color),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.txt.labelSmall?.copyWith(
                      color: color,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
