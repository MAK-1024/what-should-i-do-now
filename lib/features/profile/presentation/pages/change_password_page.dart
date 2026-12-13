import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/di/injection.dart';
import 'package:wsidappp/core/error/supabase_error_mapper.dart';
import 'package:wsidappp/core/errors/failure.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_state.dart';
import 'package:wsidappp/features/auth/presentation/pages/forgot_password_otp_page.dart';
import 'package:wsidappp/features/profile/presentation/widgets/profile_page_widgets/cards/update_password_card.dart';
import 'package:wsidappp/shared/widgets/custom_app_bar.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_gradient_background.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Settings sub-screen for logged-in users to update their password without
/// requiring an email or OTP code.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({
    super.key,
    this.userEmail = '',
  });

  final String userEmail;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentPasswordController =
      TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  bool _isSendingRecovery = false;
  String? _inlineError;

  String _resolveEmail() {
    final String passed = widget.userEmail.trim();
    if (passed.isNotEmpty) return passed;
    try {
      if (getIt.isRegistered<SupabaseClient>()) {
        return getIt<SupabaseClient>().auth.currentUser?.email ?? '';
      }
    } catch (_) {}
    return '';
  }

  Future<void> _startInAppForgotPassword() async {
    final String email = _resolveEmail();
    if (email.isEmpty || _isSaving || _isSendingRecovery) return;

    setState(() {
      _inlineError = null;
      _isSendingRecovery = true;
    });
    final AuthCubit authCubit = context.read<AuthCubit>();
    final bool ok = await authCubit.sendPasswordResetOtp(email: email);
    if (!mounted) return;
    setState(() => _isSendingRecovery = false);

    if (!ok) {
      final (String, AppErrorCode?)? err = authCubit.state.mapOrNull(
        error: (e) => (e.message, e.errorCode),
      );
      if (err != null) {
        final l10n = context.l10n;
        setState(
          () => _inlineError = err.$2?.toLocalizedMessage(l10n) ?? err.$1,
        );
      }
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordOtpPage(
          initialEmail: email,
          codeAlreadySent: true,
          returnToPersonalInfo: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _inlineError = null);
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final result = await context.read<AuthCubit>().updatePassword(
          currentPassword: _currentPasswordController.text,
          newPassword: _newPasswordController.text,
        );
    if (!mounted) return;
    setState(() => _isSaving = false);

    final l10n = context.l10n;
    result.fold(
      (failure) {
        setState(
          () => _inlineError = failure.errorCode != null
              ? failure.toLocalizedMessage(l10n)
              : localizePasswordUpdateError(failure.message, l10n),
        );
      },
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.passwordUpdatedSuccess),
            backgroundColor: AppColors.primary,
          ),
        );
        Navigator.of(context).pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      appBar: WsidAppBar.sub(title: l10n.changePassword),
      body: WsidGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: WsidCardContainer(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    20,
                    24,
                    20,
                    28,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        if (_inlineError != null) ...<Widget>[
                          Container(
                            padding: const EdgeInsetsDirectional.all(12),
                            decoration: BoxDecoration(
                              color:
                                  context.colors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: context.colors.error
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              _inlineError!,
                              textAlign: TextAlign.start,
                              style: context.typo.body.copyWith(
                                color: context.colors.error,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        WsidTextField(
                          controller: _currentPasswordController,
                          label: l10n.currentPasswordLabel,
                          hintText: '••••••••',
                          prefixIcon: Icons.lock_outline,
                          obscureText: _obscureCurrent,
                          textInputAction: TextInputAction.next,
                          onToggleObscure: () => setState(
                            () => _obscureCurrent = !_obscureCurrent,
                          ),
                          validator: (String? value) {
                            if (value == null || value.isEmpty) {
                              return l10n.currentPasswordRequired;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        WsidTextField(
                          controller: _newPasswordController,
                          label: l10n.newPasswordLabel,
                          hintText: '••••••••',
                          prefixIcon: Icons.lock_reset_outlined,
                          obscureText: _obscureNew,
                          textInputAction: TextInputAction.next,
                          onToggleObscure: () =>
                              setState(() => _obscureNew = !_obscureNew),
                          validator: (String? value) {
                            if (value == null || value.length < 8) {
                              return l10n.passwordMin8Chars;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),
                        WsidTextField(
                          controller: _confirmPasswordController,
                          label: l10n.confirmPasswordLabel,
                          hintText: '••••••••',
                          prefixIcon: Icons.lock_reset_outlined,
                          obscureText: _obscureConfirm,
                          textInputAction: TextInputAction.done,
                          onToggleObscure: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          onFieldSubmitted: (_) => _submit(),
                          validator: (String? value) {
                            if (value != _newPasswordController.text) {
                              return l10n.passwordsDoNotMatch;
                            }
                            return null;
                          },
                        ),
                        if (_resolveEmail().isNotEmpty)
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: WsidButton(
                              label: l10n.forgotPassword,
                              variant: WsidButtonVariant.link,
                              size: WsidButtonSize.small,
                              onPressed: (_isSaving || _isSendingRecovery)
                                  ? null
                                  : _startInAppForgotPassword,
                            ),
                          ),
                        const SizedBox(height: 20),
                        WsidButton(
                          onPressed: (_isSaving || _isSendingRecovery)
                              ? null
                              : _submit,
                          label: l10n.updatePasswordButton,
                          isLoading: _isSaving,
                          isExpanded: true,
                          size: WsidButtonSize.large,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
