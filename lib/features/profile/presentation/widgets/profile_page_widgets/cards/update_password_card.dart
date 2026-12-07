import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wsidappp/config/theme/app_colors.dart';
import 'package:wsidappp/config/theme/theme_extensions.dart';
import 'package:wsidappp/core/l10n/app_localizations.dart';
import 'package:wsidappp/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:wsidappp/shared/widgets/wsid_button.dart';
import 'package:wsidappp/shared/widgets/wsid_card_container.dart';
import 'package:wsidappp/shared/widgets/wsid_text_field.dart';

/// Maps Supabase password-update error messages to localized user-facing text.
String localizePasswordUpdateError(String rawMessage, AppLocalizations l10n) {
  final String lower = rawMessage.toLowerCase();
  if (lower.contains('invalid login credentials') ||
      lower.contains('invalid_credentials')) {
    return l10n.wrongCurrentPasswordError;
  }
  if (lower.contains('new password should be different') ||
      lower.contains('same_password') ||
      lower.contains('different from the old password')) {
    return l10n.samePasswordError;
  }
  return rawMessage;
}

/// Rounded card allowing email/password users to update their password directly
/// from the Edit Profile screen.
class UpdatePasswordCard extends StatefulWidget {
  const UpdatePasswordCard({super.key});

  @override
  State<UpdatePasswordCard> createState() => _UpdatePasswordCardState();
}

class _UpdatePasswordCardState extends State<UpdatePasswordCard> {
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
  String? _inlineError;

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
          () => _inlineError = localizePasswordUpdateError(
            failure.message,
            l10n,
          ),
        );
      },
      (_) {
        _currentPasswordController.clear();
        _newPasswordController.clear();
        _confirmPasswordController.clear();
        _formKey.currentState?.reset();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.passwordUpdatedSuccess),
            backgroundColor: AppColors.primary,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return WsidCardContainer(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 20, 16, 20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.warning50,
                    borderRadius: context.radius.md,
                  ),
                  child: const Icon(
                    Icons.lock_outline,
                    size: 20,
                    color: AppColors.warning700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.updatePasswordTitle,
                        style: context.typo.title2Bold.copyWith(
                          color: context.brand.headlineText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.changePasswordSubtitle,
                        style: context.typo.body.copyWith(
                          fontSize: 13,
                          color: context.brand.hintText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_inlineError != null) ...<Widget>[
              Container(
                padding: const EdgeInsetsDirectional.all(12),
                decoration: BoxDecoration(
                  color: context.colors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: context.colors.error.withValues(alpha: 0.4),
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
              onToggleObscure: () =>
                  setState(() => _obscureCurrent = !_obscureCurrent),
              validator: (String? value) {
                if (value == null || value.isEmpty) {
                  return l10n.currentPasswordRequired;
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            WsidTextField(
              controller: _confirmPasswordController,
              label: l10n.confirmNewPasswordLabel,
              hintText: '••••••••',
              prefixIcon: Icons.lock_reset_outlined,
              obscureText: _obscureConfirm,
              textInputAction: TextInputAction.done,
              onToggleObscure: () =>
                  setState(() => _obscureConfirm = !_obscureConfirm),
              onFieldSubmitted: (_) => _submit(),
              validator: (String? value) {
                if (value != _newPasswordController.text) {
                  return l10n.passwordsDoNotMatch;
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            WsidButton(
              onPressed: _isSaving ? null : _submit,
              label: l10n.updatePasswordButton,
              isLoading: _isSaving,
              isExpanded: true,
              size: WsidButtonSize.large,
            ),
          ],
        ),
      ),
    );
  }
}
