import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/shared/widgets/brand_surface_card.dart';

/// Fallback link card (`446:409`) used for non-video URLs.
class TaskLinkPreviewCard extends StatelessWidget {
  const TaskLinkPreviewCard({
    super.key,
    required this.url,
    this.onTap,
  });

  final String url;
  final VoidCallback? onTap;

  String get _title {
    final String trimmed = url.trim();
    final Uri? uri = Uri.tryParse(
      trimmed.contains('://') ? trimmed : 'https://$trimmed',
    );
    if (uri == null) return url;
    final String path = uri.path;
    if (path.isNotEmpty && path != '/') {
      final Iterable<String> segments =
          path.split('/').where((String s) => s.isNotEmpty);
      if (segments.isNotEmpty) {
        return Uri.decodeComponent(segments.last);
      }
    }
    return uri.host.replaceFirst(RegExp(r'^www\.'), '');
  }

  String get _domain {
    final String trimmed = url.trim();
    final Uri? uri = Uri.tryParse(
      trimmed.contains('://') ? trimmed : 'https://$trimmed',
    );
    final String host = uri?.host.replaceFirst(RegExp(r'^www\.'), '') ?? '';
    return host.isNotEmpty ? host : url;
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return BrandSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 16, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: brand.linkThumbBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.link_rounded,
              color: context.isLightTheme
                  ? AppColors.green700
                  : brand.iconOnTint,
              size: 28,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.isLightTheme
                      ? context.typo.bodyBold.copyWith(color: brand.headlineText)
                      : context.txt.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: context.colors.primary,
                        ),
                ),
                const SizedBox(height: 2),
                Text(
                  _domain,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.isLightTheme
                      ? context.typo.caption.copyWith(color: brand.mutedText)
                      : context.txt.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: brand.mutedText,
          ),
        ],
      ),
    );
  }
}
