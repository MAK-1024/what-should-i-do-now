import 'package:flutter/material.dart';

import 'package:wsidappp/config/theme/theme_extensions.dart';

/// Highlighted in-progress / suggestion task banner (`317:2196`).
class WsidTaskBanner extends StatelessWidget {
  const WsidTaskBanner({
    super.key,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
  });

  final String label;
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: brand.taskBannerBackground,
        borderRadius: context.radius.card,
        border: Border.all(
          color: brand.taskBannerBorder,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: context.typo.captionBold.copyWith(
              color: brand.taskBannerLabel,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: context.typo.title2Bold.copyWith(
              color: brand.taskBannerTitle,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  subtitle,
                  style: context.typo.body.copyWith(
                    color: brand.taskBannerSubtitle,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  foregroundColor: brand.taskBannerAction,
                  side: BorderSide(color: brand.taskBannerAction),
                  shape: const StadiumBorder(),
                  textStyle: context.typo.title1Bold,
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
