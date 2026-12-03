import 'package:flutter/material.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';

/// Focus tab placeholder.
class FocusPage extends StatelessWidget {
  const FocusPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: WsidAppBar.main(title: context.l10n.focus),
      body: Center(
        child: Text(
          'focus timer here',
          style: context.typo.title1.copyWith(color: context.brand.bodyText),
        ),
      ),
    );
  }
}
