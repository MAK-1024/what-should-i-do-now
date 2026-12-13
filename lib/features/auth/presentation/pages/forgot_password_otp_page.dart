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
import 'package:wsidappp/features/auth/presentation/pages/reset_new_password_page.dart';
import 'package:wsidappp/features/auth/presentation/widgets/auth_page_widgets/shared/otp_code_input.dart';
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Step 1 of Forgot Password: sends a 6-digit recovery OTP (`OtpType.recovery`)
/// and verifies it before navigating to [ResetNewPasswordPage].
class ForgotPasswordOtpPage extends StatefulWidget {
  const ForgotPasswordOtpPage({
    super.key,
    this.initialEmail = '',
    this.codeAlreadySent = false,
    this.returnToPersonalInfo = false,
  });

  final String initialEmail;
  final bool codeAlreadySent;
  final bool returnToPersonalInfo;

  @override
  State<ForgotPasswordOtpPage> createState() => _ForgotPasswordOtpPageState();
}

class _ForgotPasswordOtpPageState extends State<ForgotPasswordOtpPage> {
  static const int _cooldownSeconds = 60;
  static final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final GlobalKey<FormState> _emailFormKey = GlobalKey<FormState>();
  late final TextEditingController _emailController =
      TextEditingController(text: widget.initialEmail);

  late bool _codeSent = widget.codeAlreadySent;
  String _otpCode = '';
  String? _otpError;
  int _secondsRemaining = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    if (widget.codeAlreadySent) {
      _startCooldown();
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _emailController.dispose();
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

  Future<void> _verifyOtp() async {
    final l10n = context.l10n;
    if (_otpCode.trim().length != 6) {
      setState(() => _otpError = l10n.otpCodeInvalid);
      return;
    }
    setState(() => _otpError = null);

    final bool ok = await context.read<AuthCubit>().verifyRecoveryOtp(
          email: _emailController.text.trim(),
          code: _otpCode.trim(),
        );
    if (ok && mounted) {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => ResetNewPasswordPage(
            returnToPersonalInfo: widget.returnToPersonalInfo,
          ),
        ),
      );
    }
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
                  error: (String message, AppErrorCode? errorCode) {
                    final String localized =
                        errorCode?.toLocalizedMessage(l10n) ?? message;
                    if (_codeSent) {
                      setState(() => _otpError = localized);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(localized),
                          backgroundColor: context.colors.error,
                        ),
                      );
                    }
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
                              l10n.forgotPasswordTitle,
                              textAlign: TextAlign.center,
                              style: context.screenTitleStyle,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _codeSent
                                  ? l10n.recoveryOtpSentSubtitle(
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
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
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
                                        final String trimmed =
                                            value?.trim() ?? '';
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
                              Column(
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
                                      if (_otpError != null &&
                                          code.length == 6) {
                                        setState(() => _otpError = null);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  WsidButton(
                                    onPressed: isLoading ? null : _verifyOtp,
                                    label: l10n.verifyCodeButton,
                                    isLoading: isLoading,
                                    isExpanded: true,
                                    size: WsidButtonSize.large,
                                  ),
                                  const SizedBox(height: 12),
                                  Center(
                                    child: TextButton(
                                      onPressed: (_secondsRemaining > 0 ||
                                              isLoading)
                                          ? null
                                          : _resendCode,
                                      child: Text(
                                        _secondsRemaining > 0
                                            ? l10n.resendCodeCooldown(
                                                _secondsRemaining,
                                              )
                                            : l10n.resendCodeButton,
                                        style: context.typo.bodyBold.copyWith(
                                          color: _secondsRemaining > 0
                                              ? context.brand.hintText
                                              : context.brand.primaryAction,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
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
