import 'package:flutter/material.dart';
import 'package:wsidappp/core/constants/app_assets.dart';

/// App icon and Da'oob wordmark positioned cleanly.
class SplashBrandSection extends StatelessWidget {
  const SplashBrandSection({
    super.key,
    required this.wordmarkSemanticsLabel,
  });

  final String wordmarkSemanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: wordmarkSemanticsLabel,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Image.asset(
                AppAssets.appIcon,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "Da'oob",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 40,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: Color(0xFF4F795E),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'دَؤوب',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Tajawal',
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: Color(0xFF4F795E),
              ),
            ),
          ],
        ),
      ),
    );
  }
}