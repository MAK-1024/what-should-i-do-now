import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wsidappp/config/routes/route_list.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/settings/app_settings_cubit.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/onboarding/presentation/widgets/onboarding_page_widgets/sections/onboarding_actions.dart';
import 'package:wsidappp/features/onboarding/presentation/widgets/onboarding_page_widgets/sections/onboarding_slide.dart';
import 'package:wsidappp/features/onboarding/presentation/widgets/onboarding_page_widgets/shared/onboarding_page_indicator.dart';

/// Three-slide onboarding: brand wordmark, swipeable mascot slides, page
/// indicator and skip / next actions.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  /// Reference frame height; vertical offsets scale proportionally to it.
  static const double _designHeight = 932;
  static const double _maxContentWidth = 430;
  static const double _controlsHeight = 80;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_onboarding', true);
    await prefs.setBool('has_completed_onboarding', true);
    await prefs.setBool('onboarding_complete', true);
    if (mounted) context.go(RouteList.auth);
  }

  void _onNextPressed(int pageCount) {
    if (_currentPage == pageCount - 1) {
      _completeOnboarding();
      return;
    }
    final Duration duration = AppMotion.of(context, AppMotion.medium);
    if (duration == Duration.zero) {
      _pageController.jumpToPage(_currentPage + 1);
    } else {
      _pageController.nextPage(duration: duration, curve: AppMotion.standard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final EdgeInsets safeArea = MediaQuery.paddingOf(context);

    final List<OnboardingSlide> slides = <OnboardingSlide>[
      OnboardingSlide(
        imagePath: AppAssets.joyful,
        imageSize: 224,
        title: l10n.onboardingTitle1,
        subtitle: l10n.onboardingSubtitle1,
      ),
      OnboardingSlide(
        imagePath: AppAssets.checklist,
        imageSize: 224,
        title: l10n.onboardingTitle2,
        subtitle: l10n.onboardingSubtitle2,
      ),
      OnboardingSlide(
        imagePath: AppAssets.hourglass,
        imageSize: 224,
        title: l10n.onboardingTitle3,
        subtitle: l10n.onboardingSubtitle3,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              AppAssets.onboardingBackground,
              fit: BoxFit.cover,
            ),
          ),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double scale = constraints.maxHeight / _designHeight;
              final double contentTop = math.max(safeArea.top + 24, 56 * scale);
              final double controlsBottom =
                  math.max(safeArea.bottom + 16, 127 * scale);

              return Stack(
                children: <Widget>[
                  Positioned(
                    top: contentTop,
                    bottom: controlsBottom + _controlsHeight,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: _maxContentWidth),
                        child: PageView(
                          controller: _pageController,
                          onPageChanged: (int index) =>
                              setState(() => _currentPage = index),
                          children: slides
                              .map(
                                (OnboardingSlide slide) => Align(
                                  alignment: Alignment.center,
                                  child: slide,
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: controlsBottom,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                            const BoxConstraints(maxWidth: _maxContentWidth),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              OnboardingPageIndicator(
                                count: slides.length,
                                currentIndex: _currentPage,
                              ),
                              const SizedBox(height: 28),
                              OnboardingActions(
                                isLastPage: _currentPage == slides.length - 1,
                                onSkip: _completeOnboarding,
                                onNext: () => _onNextPressed(slides.length),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: safeArea.top + 8,
                    end: 16,
                    child: const _OnboardingLanguageMenu(),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OnboardingLanguageMenu extends StatelessWidget {
  const _OnboardingLanguageMenu();

  String _flagForCode(String code) => switch (code) {
        'en' => '🇺🇸',
        'ar' => '🇸🇦',
        'it' => '🇮🇹',
        _ => '🌐',
      };

  @override
  Widget build(BuildContext context) {
    AppSettingsCubit? settingsCubit;
    try {
      settingsCubit = context.watch<AppSettingsCubit>();
    } catch (_) {}
    if (settingsCubit == null) return const SizedBox.shrink();

    final l10n = context.l10n;
    final brand = context.brand;
    final String activeCode = settingsCubit.state.locale?.languageCode ?? 'system';

    return Material(
      color: brand.cardFill.withValues(alpha: 0.9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: context.colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: PopupMenuButton<String>(
        key: const ValueKey<String>('onboarding-language-switcher'),
        tooltip: l10n.language,
        onSelected: (String value) => settingsCubit!.setLanguage(value),
        itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
          _buildItem(
            value: 'system',
            flag: '🌐',
            label: l10n.systemDefault,
            active: activeCode == 'system',
          ),
          _buildItem(
            value: 'en',
            flag: '🇺🇸',
            label: 'English',
            active: activeCode == 'en',
          ),
          _buildItem(
            value: 'ar',
            flag: '🇸🇦',
            label: 'العربية',
            active: activeCode == 'ar',
          ),
          _buildItem(
            value: 'it',
            flag: '🇮🇹',
            label: 'Italiano',
            active: activeCode == 'it',
          ),
        ],
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                _flagForCode(activeCode),
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: brand.headlineText,
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _buildItem({
    required String value,
    required String flag,
    required String label,
    required bool active,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: <Widget>[
          Text(flag, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          if (active)
            const Icon(
              Icons.check_rounded,
              size: 18,
              color: AppColors.primary,
            ),
        ],
      ),
    );
  }
}
