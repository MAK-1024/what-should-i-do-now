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

/// Screen for verifying a 6-digit sign-up email OTP (`OtpType.signup`).
class EmailOtpVerificationPage extends StatefulWidget {
  const EmailOtpVerificationPage({
    super.key,
    required this.email,
    this.password = '',
    this.displayName = '',
  });

  final String email;
  final String password;
  final String displayName;

  @override
  State<EmailOtpVerificationPage> createState() =>
      _EmailOtpVerificationPageState();
}

class _EmailOtpVerificationPageState extends State<EmailOtpVerificationPage> {
  static const int _cooldownSeconds = 60;

  String _code = '';
  String? _otpError;
  int _secondsRemaining = _cooldownSeconds;
  Timer? _cooldownTimer;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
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

  Future<void> _verify() async {
    final l10n = context.l10n;
    if (_code.trim().length != 6) {
      setState(() => _otpError = l10n.otpCodeInvalid);
      return;
    }
    setState(() => _otpError = null);

    final bool ok = await context.read<AuthCubit>().verifySignUpOtp(
          email: widget.email,
          code: _code.trim(),
          password: widget.password,
          displayName: widget.displayName,
        );
    if (ok && mounted) {
      Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
    }
  }

  Future<void> _resend() async {
    if (_secondsRemaining > 0 || _isResending) return;
    setState(() => _isResending = true);
    final result = await context
        .read<AuthCubit>()
        .resendSignUpOtp(email: widget.email);
    if (!mounted) return;
    setState(() => _isResending = false);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failure.toLocalizedMessage(context.l10n)),
            backgroundColor: context.colors.error,
          ),
        );
      },
      (_) {
        _startCooldown();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.l10n.codeSentToast),
            backgroundColor: AppColors.primary,
          ),
        );
      },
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
                  error: (String message, AppErrorCode? errorCode) {
                    setState(
                      () => _otpError =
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
                          24,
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
                                AppAssets.authRegister,
                                width: 170,
                                height: 155,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              l10n.verifyEmailTitle,
                              textAlign: TextAlign.center,
                              style: context.screenTitleStyle,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              l10n.verifyEmailSubtitle(widget.email),
                              textAlign: TextAlign.center,
                              style: context.screenSubtitleStyle,
                            ),
                            const SizedBox(height: 24),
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
                                _code = code;
                                if (_otpError != null) {
                                  setState(() => _otpError = null);
                                }
                              },
                              onCompleted: (_) => _verify(),
                            ),
                            const SizedBox(height: 24),
                            WsidButton(
                              onPressed: isLoading ? null : _verify,
                              label: l10n.verifyCodeButton,
                              isLoading: isLoading,
                              isExpanded: true,
                              size: WsidButtonSize.large,
                            ),
                            const SizedBox(height: 12),
                            Center(
                              child: WsidButton(
                                onPressed:
                                    (_secondsRemaining > 0 || _isResending || isLoading)
                                        ? null
                                        : _resend,
                                label: _secondsRemaining > 0
                                    ? l10n.resendCodeCooldown(_secondsRemaining)
                                    : l10n.resendCodeButton,
                                variant: WsidButtonVariant.link,
                                size: WsidButtonSize.small,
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
