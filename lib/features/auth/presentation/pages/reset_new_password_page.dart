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
import 'package:wsidappp/shared/widgets/floating_mascot.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Step 2 of Forgot Password: sets a new password on the verified recovery session.
class ResetNewPasswordPage extends StatefulWidget {
  const ResetNewPasswordPage({
    super.key,
    this.returnToPersonalInfo = false,
  });

  /// When true (launched from inside Personal Info -> Change Password), pops
  /// back to Personal Info instead of resetting to root.
  final bool returnToPersonalInfo;

  @override
  State<ResetNewPasswordPage> createState() => _ResetNewPasswordPageState();
}

class _ResetNewPasswordPageState extends State<ResetNewPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<AuthCubit>().updateRecoveredPassword(
          newPassword: _newPasswordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, Object? _) {
        if (didPop) {
          context.read<AuthCubit>().cancelPasswordRecovery();
        }
      },
      child: Scaffold(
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
                      final ScaffoldMessengerState messenger =
                          ScaffoldMessenger.of(context);
                      final NavigatorState navigator = Navigator.of(context);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(l10n.passwordResetSuccessToast),
                          backgroundColor: AppColors.primary,
                        ),
                      );
                      context.read<AuthCubit>().completePasswordReset(profile);
                      if (widget.returnToPersonalInfo) {
                        // Pop ResetNewPasswordPage, ForgotPasswordOtpPage, and ChangePasswordPage
                        // back to Edit Personal Info.
                        int pops = 0;
                        navigator.popUntil((Route<dynamic> r) {
                          if (r.isFirst) return true;
                          return pops++ >= 3;
                        });
                      } else {
                        navigator.popUntil((Route<dynamic> r) => r.isFirst);
                      }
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
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: IconButton(
                                    onPressed: isLoading
                                        ? null
                                        : () {
                                            context
                                                .read<AuthCubit>()
                                                .cancelPasswordRecovery();
                                            Navigator.of(context).pop();
                                          },
                                    icon: const Icon(Icons.arrow_back_rounded),
                                  ),
                                ),
                                FloatingMascot(
                                  offsetY: 6,
                                  child: Image.asset(
                                    AppAssets.qustion,
                                    width: 140,
                                    height: 135,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.resetPasswordTitle,
                                  textAlign: TextAlign.center,
                                  style: context.screenTitleStyle,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  l10n.resetNewPasswordSubtitle,
                                  textAlign: TextAlign.center,
                                  style: context.screenSubtitleStyle,
                                ),
                                const SizedBox(height: 24),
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
                                  prefixIcon: Icons.lock_outline,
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
                                const SizedBox(height: 24),
                                WsidButton(
                                  onPressed: isLoading ? null : _submit,
                                  label: l10n.resetPasswordButton,
                                  isLoading: isLoading,
                                  isExpanded: true,
                                  size: WsidButtonSize.large,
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
      ),
    );
  }
}
