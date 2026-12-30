import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:wsidappp/shared/widgets/wsid_snack_bar.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/core/utils/app_motion.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/auth/presentation/pages/email_otp_verification_page.dart';
import 'package:wsidappp/features/auth/presentation/pages/forgot_password_otp_page.dart';
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';
import 'package:wsidappp/features/auth/presentation/widgets/auth_page_widgets/shared/auth_mode_switch.dart';

/// Login and register screen aligned with Figma frames `181:379` / `18:5`.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _signUpFormKey = GlobalKey<FormState>();

  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();

  final TextEditingController _signUpNameController = TextEditingController();
  final TextEditingController _signUpEmailController = TextEditingController();
  final TextEditingController _signUpPasswordController =
      TextEditingController();

  bool _isSignUp = false;
  bool _obscureLoginPassword = true;
  bool _obscureSignUpPassword = true;

  static const double _cardMaxWidth = 390;
  static const double _loginMascotHeight = 230;
  static const double _registerMascotHeight = 205;
  static const double _mascotWidth = 224;

  GlobalKey<FormState> get _activeFormKey =>
      _isSignUp ? _signUpFormKey : _loginFormKey;

  TextEditingController get _activeEmailController =>
      _isSignUp ? _signUpEmailController : _loginEmailController;

  TextEditingController get _activePasswordController =>
      _isSignUp ? _signUpPasswordController : _loginPasswordController;

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_activeFormKey.currentState?.validate() ?? false)) return;

    final cubit = context.read<AuthCubit>();
    final email = _activeEmailController.text.trim();
    final password = _activePasswordController.text;

    if (_isSignUp) {
      cubit.signUp(
        email: email,
        password: password,
        displayName: _signUpNameController.text.trim(),
      );
    } else {
      cubit.signIn(email: email, password: password);
    }
  }

  void _toggleMode(bool isLoading) {
    if (isLoading) return;
    _activeFormKey.currentState?.reset();
    setState(() {
      _isSignUp = !_isSignUp;
      _obscureLoginPassword = true;
      _obscureSignUpPassword = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              AppAssets.authBackground,
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: BlocConsumer<AuthCubit, AuthState>(
              listener: (BuildContext context, AuthState state) {
                state.whenOrNull(
                  awaitingEmailVerification: (
                    String email,
                    String password,
                    String displayName,
                  ) {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => EmailOtpVerificationPage(
                          email: email,
                          password: password,
                          displayName: displayName,
                        ),
                      ),
                    );
                  },
                  error: (String message, AppErrorCode? errorCode) {
                    WsidSnackBar.showError(
                      context,
                      errorCode?.toLocalizedMessage(l10n) ?? message,
                    );
                  },
                );
              },
              builder: (BuildContext context, AuthState state) {
                final bool isLoading = state.maybeWhen(
                  loading: () => true,
                  orElse: () => false,
                );
                final Duration motion = AppMotion.of(context, AppMotion.medium);

                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: _cardMaxWidth),
                      child: _AuthFormShell(
                        child: Form(
                            key: _activeFormKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                FloatingMascot(
                                  offsetY: 6.0,
                                  duration: const Duration(milliseconds: 2400),
                                  child: SizedBox(
                                    width: _mascotWidth,
                                    height: _isSignUp
                                        ? _registerMascotHeight
                                        : _loginMascotHeight,
                                    child: Image.asset(
                                      _isSignUp
                                          ? AppAssets.authRegister
                                          : AppAssets.authLogin,
                                      fit: BoxFit.contain,
                                      filterQuality: FilterQuality.high,
                                    ),
                                  )
                                      .animate(key: ValueKey<bool>(_isSignUp))
                                      .fadeIn(
                                        duration: motion,
                                        curve: AppMotion.standard,
                                      ),
                                ),
                                const SizedBox(height: 32),
                                Text(
                                  _isSignUp
                                      ? l10n.createAccountTitle
                                      : l10n.welcomeBack,
                                  textAlign: TextAlign.center,
                                  style: context.screenTitleStyle,
                                ),
                                Text(
                                  _isSignUp
                                      ? l10n.createAccountSubtitle
                                      : l10n.logInSubtitle,
                                  textAlign: TextAlign.center,
                                  style: context.screenSubtitleStyle,
                                ),
                                const SizedBox(height: 32),
                                if (_isSignUp) ...<Widget>[
                                  WsidTextField(
                                    controller: _signUpNameController,
                                    label: l10n.nameLabel,
                                    hintText: l10n.nameFieldPlaceholder,
                                    prefixIcon: Icons.person_outline,
                                    textInputAction: TextInputAction.next,
                                    validator: (String? value) {
                                      final String trimmed =
                                          value?.trim() ?? '';
                                      if (trimmed.isEmpty) {
                                        return l10n.enterDisplayNamePrompt;
                                      }
                                      if (trimmed.length < 2) {
                                        return l10n.nameTooShort;
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                ],
                                WsidTextField(
                                  controller: _activeEmailController,
                                  label: l10n.emailLabel,
                                  hintText: l10n.emailFieldPlaceholder,
                                  prefixIcon: Icons.person_outline,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  validator: (String? value) {
                                    final String trimmed = value?.trim() ?? '';
                                    if (trimmed.isEmpty) {
                                      return l10n.enterEmailPrompt;
                                    }
                                    if (!_emailRegex.hasMatch(trimmed)) {
                                      return l10n.invalidEmailError;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 24),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    WsidTextField(
                                      controller: _activePasswordController,
                                      label: _isSignUp
                                          ? l10n.createPasswordLabel
                                          : l10n.passwordLabel,
                                      hintText: '••••••••',
                                      prefixIcon: Icons.lock_outline,
                                      textInputAction: TextInputAction.done,
                                      obscureText: _isSignUp
                                          ? _obscureSignUpPassword
                                          : _obscureLoginPassword,
                                      onToggleObscure: () {
                                        setState(() {
                                          if (_isSignUp) {
                                            _obscureSignUpPassword =
                                                !_obscureSignUpPassword;
                                          } else {
                                            _obscureLoginPassword =
                                                !_obscureLoginPassword;
                                          }
                                        });
                                      },
                                      onFieldSubmitted: (_) => _submit(),
                                      validator: (String? value) {
                                        final String text = value ?? '';
                                        if (text.isEmpty) {
                                          return l10n.enterPasswordPrompt;
                                        }
                                        if (_isSignUp && text.length < 8) {
                                          return l10n.passwordMin8Chars;
                                        }
                                        if (!_isSignUp && text.length < 6) {
                                          return l10n.passwordTooShort;
                                        }
                                        return null;
                                      },
                                    ),
                                    if (!_isSignUp)
                                      Align(
                                        alignment: AlignmentDirectional.centerEnd,
                                        child: WsidButton(
                                          label: l10n.forgotPassword,
                                          variant: WsidButtonVariant.link,
                                          size: WsidButtonSize.small,
                                          onPressed: isLoading
                                              ? null
                                              : () {
                                                  Navigator.of(context)
                                                      .push<void>(
                                                    MaterialPageRoute<void>(
                                                      builder: (_) =>
                                                          ForgotPasswordOtpPage(
                                                        initialEmail:
                                                            _loginEmailController
                                                                .text
                                                                .trim(),
                                                      ),
                                                    ),
                                                  );
                                                },
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                WsidButton(
                                  onPressed: isLoading ? null : _submit,
                                  label: _isSignUp
                                      ? l10n.createAccountButton
                                      : l10n.logInButton,
                                  size: WsidButtonSize.large,
                                  isLoading: isLoading,
                                  isExpanded: true,
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: <Widget>[
                                    Expanded(
                                      child: Divider(
                                        color: context.colors.outlineVariant,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Text(
                                        l10n.orDivider,
                                        style: context.metaTextStyle,
                                      ),
                                    ),
                                    Expanded(
                                      child: Divider(
                                        color: context.colors.outlineVariant,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (!kIsWeb &&
                                    defaultTargetPlatform ==
                                        TargetPlatform.iOS) ...<Widget>[
                                  SizedBox(
                                    height: 48,
                                    child: FilledButton(
                                      key: const ValueKey<String>(
                                        'auth-apple-btn',
                                      ),
                                      onPressed: isLoading
                                          ? null
                                          : () => context
                                              .read<AuthCubit>()
                                              .signInWithApple(),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: context.isLightTheme
                                            ? Colors.black
                                            : Colors.white,
                                        foregroundColor: context.isLightTheme
                                            ? Colors.white
                                            : Colors.black,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: context.radius.lg,
                                        ),
                                        textStyle: context.typo.title2Bold,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: <Widget>[
                                          const Icon(Icons.apple, size: 22),
                                          const SizedBox(width: 8),
                                          Flexible(
                                            child: Text(
                                              l10n.continueWithApple,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                SizedBox(
                                  height: 48,
                                  child: OutlinedButton(
                                    key: const ValueKey<String>(
                                      'auth-google-btn',
                                    ),
                                    onPressed: isLoading
                                        ? null
                                        : () => context
                                            .read<AuthCubit>()
                                            .signInWithGoogle(),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: context.isLightTheme
                                          ? context.brand.headlineText
                                          : context.colors.onSurface,
                                      side: BorderSide(
                                        color: context.colors.outlineVariant,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: context.radius.lg,
                                      ),
                                      textStyle: context.typo.title2Bold,
                                    ),
                                    child: isLoading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          )
                                        : Row(
                                            mainAxisSize: MainAxisSize.min,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              const _GoogleGLogo(),
                                              const SizedBox(width: 10),
                                              Flexible(
                                                child: Text(
                                                  l10n.continueWithGoogle,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                AuthModeSwitch(
                                  prompt: _isSignUp
                                      ? l10n.alreadyHaveAccountLink
                                      : l10n.newHere,
                                  actionLabel: _isSignUp
                                      ? l10n.logInLink
                                      : l10n.createAccountLink,
                                  enabled: !isLoading,
                                  onTap: () => _toggleMode(isLoading),
                                ),
                              ],
                            ),
                          ),
                    ),
                  ),
                ),
              );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthFormShell extends StatelessWidget {
  const _AuthFormShell({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WsidCardContainer(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: child,
    );
  }
}

class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: context.colors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: const Text(
        'G',
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: Color(0xFF4285F4),
          height: 1,
        ),
      ),
    );
  }
}