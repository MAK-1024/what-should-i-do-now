import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/constants/app_assets.dart';
import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/auth/presentation/widgets/auth_page_widgets/shared/otp_code_input.dart';
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Two-step Forgot Password screen using 6-digit Email OTP (`OtpType.recovery`).
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({
    super.key,
    this.initialEmail = '',
  });

  final String initialEmail;

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  static const int _cooldownSeconds = 60;

  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _resetFormKey = GlobalKey<FormState>();
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _codeSent = false;
  String _otpCode = '';
  String? _otpError;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  int _secondsRemaining = 0;
  Timer? _cooldownTimer;

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _secondsRemaining = _cooldownSeconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining--);
      }
    });
  }

  Future<void> _sendCode() async {
    if (!_emailFormKey.currentState!.validate()) return;
    final bool ok = await context.read<AuthCubit>().sendPasswordResetOtp(
          email: _emailController.text.trim(),
        );
    if (ok && mounted) {
      setState(() => _codeSent = true);
      _startCooldown();
    }
  }

  Future<void> _resendCode() async {
    if (_secondsRemaining > 0) return;
    final bool ok = await context.read<AuthCubit>().sendPasswordResetOtp(
          email: _emailController.text.trim(),
        );
    if (ok && mounted) {
      _startCooldown();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.codeSentToast),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }

  Future<void> _submitReset() async {
    final l10n = context.l10n;
    if (_otpCode.trim().length != 6) {
      setState(() => _otpError = l10n.otpCodeInvalid);
      return;
    }
    setState(() => _otpError = null);
    if (!_resetFormKey.currentState!.validate()) return;

    await context.read<AuthCubit>().resetPasswordWithOtp(
          email: _emailController.text.trim(),
          code: _otpCode.trim(),
          newPassword: _newPasswordController.text,
        );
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
                  passwordResetSuccess: (profile) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.passwordResetSuccessToast),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                    context.read<AuthCubit>().completePasswordReset(profile);
                    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
                  },
                  error: (String message, AppErrorCode? errorCode) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          errorCode?.toLocalizedMessage(l10n) ?? message,
                        ),
                        backgroundColor: context.colors.error,
                      ),
                    );
                  },
                );
              },
              builder: (BuildContext context, AuthState state) {
                final bool isLoading = state.maybeWhen(
                  loading: () => true,
                  orElse: () => false,
                );

                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 390),
                      child: WsidCardContainer(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          20,
                          20,
                          20,
                          28,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: IconButton(
                                onPressed: isLoading
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            FloatingMascot(
                              offsetY: 6,
                              child: Image.asset(
                                AppAssets.qustion,
                                width: 150,
                                height: 145,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _codeSent
                                  ? l10n.resetPasswordTitle
                                  : l10n.forgotPasswordTitle,
                              textAlign: TextAlign.center,
                              style: context.screenTitleStyle,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _codeSent
                                  ? l10n.resetPasswordSubtitle(
                                      _emailController.text.trim(),
                                    )
                                  : l10n.forgotPasswordSubtitle,
                              textAlign: TextAlign.center,
                              style: context.screenSubtitleStyle,
                            ),
                            const SizedBox(height: 24),
                            if (!_codeSent)
                              Form(
                                key: _emailFormKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    WsidTextField(
                                      controller: _emailController,
                                      label: l10n.emailLabel,
                                      hintText: l10n.emailFieldPlaceholder,
                                      prefixIcon: Icons.email_outlined,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.done,
                                      onFieldSubmitted: (_) => _sendCode(),
                                      validator: (String? value) {
                                        if (value == null ||
                                            value.trim().isEmpty) {
                                          return l10n.enterEmailPrompt;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    WsidButton(
                                      onPressed: isLoading ? null : _sendCode,
                                      label: l10n.sendCodeButton,
                                      isLoading: isLoading,
                                      isExpanded: true,
                                      size: WsidButtonSize.large,
                                    ),
                                  ],
                                ),
                              )
                            else
                              Form(
                                key: _resetFormKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    Text(
                                      l10n.otpCodeLabel,
                                      textAlign: TextAlign.start,
                                      style: context.typo.title1Bold.copyWith(
                                        color: context.brand.fieldLabel,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    OtpCodeInput(
                                      enabled: !isLoading,
                                      errorText: _otpError,
                                      onChanged: (String code) {
                                        _otpCode = code;
                                        if (_otpError != null) {
                                          setState(() => _otpError = null);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 20),
                                    WsidTextField(
                                      controller: _newPasswordController,
                                      label: l10n.newPasswordLabel,
                                      hintText: '••••••••',
                                      prefixIcon: Icons.lock_outline,
                                      obscureText: _obscureNew,
                                      textInputAction: TextInputAction.next,
                                      onToggleObscure: () => setState(
                                        () => _obscureNew = !_obscureNew,
                                      ),
                                      validator: (String? value) {
                                        if (value == null || value.length < 6) {
                                          return l10n.passwordTooShort;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 18),
                                    WsidTextField(
                                      controller: _confirmPasswordController,
                                      label: l10n.confirmPasswordLabel,
                                      hintText: '••••••••',
                                      prefixIcon: Icons.lock_outline,
                                      obscureText: _obscureConfirm,
                                      textInputAction: TextInputAction.done,
                                      onToggleObscure: () => setState(
                                        () =>
                                            _obscureConfirm = !_obscureConfirm,
                                      ),
                                      onFieldSubmitted: (_) => _submitReset(),
                                      validator: (String? value) {
                                        if (value !=
                                            _newPasswordController.text) {
                                          return l10n.passwordsDoNotMatch;
                                        }
                                        return null;
                                      },
                                    ),
                                    const SizedBox(height: 24),
                                    WsidButton(
                                      onPressed:
                                          isLoading ? null : _submitReset,
                                      label: l10n.resetPasswordButton,
                                      isLoading: isLoading,
                                      isExpanded: true,
                                      size: WsidButtonSize.large,
                                    ),
                                    const SizedBox(height: 12),
                                    Center(
                                      child: WsidButton(
                                        onPressed:
                                            (_secondsRemaining > 0 || isLoading)
                                                ? null
                                                : _resendCode,
                                        label: _secondsRemaining > 0
                                            ? l10n.resendCodeCooldown(
                                                _secondsRemaining,
                                              )
                                            : l10n.resendCodeButton,
                                        variant: WsidButtonVariant.link,
                                        size: WsidButtonSize.small,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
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
