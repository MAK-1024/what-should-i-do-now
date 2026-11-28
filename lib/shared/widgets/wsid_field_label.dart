import 'package:flutter/material.dart';

import 'package:wsidappp/config/theme/theme_extensions.dart';

/// Field label for app-wide form inputs, with an optional required asterisk.
class WsidFieldLabel extends StatelessWidget {
  const WsidFieldLabel({
    super.key,
    required this.label,
    this.isRequired = true,
  });

  final String label;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          children: <InlineSpan>[
            TextSpan(
              text: label,
              style: context.typo.title1Bold
                  .copyWith(color: context.brand.fieldLabel),
            ),
            if (isRequired)
              TextSpan(
                text: ' *',
                style: context.typo.body.copyWith(
                  color: context.colors.error,
                  height: 1.5,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
