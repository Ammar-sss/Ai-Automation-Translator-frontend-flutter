import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/password_validator.dart';
import 'package:smart_translator_test/core/widgets/auth_password_field.dart';
import 'package:smart_translator_test/features/user/presentation/controller/user_cubit.dart';

class ChangePasswordSheet extends StatefulWidget {
  const new({super.key});

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final TextEditingController _currentPassword = TextEditingController();
  final TextEditingController _newPassword = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (_formKey.currentState?.validate() != true) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final error = await context.read<UserCubit>().changePassword(
      currentPassword: _currentPassword.text,
      newPassword: _newPassword.text,
    );

    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _isSaving = false;
        _errorMessage = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.l10n.profileChangePassword,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),
              AuthPasswordField(
                controller: _currentPassword,
                labelText: context.l10n.profileCurrentPassword,
                hintText: context.l10n.profileCurrentPasswordHint,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                validator: (val) => (val == null || val.isEmpty)
                    ? context.l10n.profilePleaseEnterCurrentPassword
                    : null,
              ),
              const SizedBox(height: 14),
              AuthPasswordField(
                controller: _newPassword,
                labelText: context.l10n.authNewPasswordLabel,
                hintText: context.l10n.authNewPasswordHint,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: (val) => PasswordValidator.validate(
                  val,
                  emptyMessage: context.l10n.authPleaseEnterNewPassword,
                  minLengthMessage: context.l10n.authPasswordMinLength,
                  uppercaseMessage: context.l10n.authPasswordUppercase,
                  lowercaseMessage: context.l10n.authPasswordLowercase,
                  digitMessage: context.l10n.authPasswordDigit,
                  specialCharacterMessage: context.l10n.authPasswordSpecial,
                  tooLongMessage: context.l10n.authPasswordTooLong,
                ),
              ),
              const SizedBox(height: 14),
              AuthPasswordField(
                controller: _confirmPassword,
                labelText: context.l10n.authConfirmNewPasswordLabel,
                hintText: context.l10n.authConfirmNewPasswordHint,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _save(),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return context.l10n.authPleaseConfirmNewPassword;
                  }
                  if (val != _newPassword.text) {
                    return context.l10n.authPasswordsDoNotMatch;
                  }
                  return null;
                },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  context.localizeErrorMessage(_errorMessage!),
                  style: TextStyle(
                    color: scheme.error,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: heroStart,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: heroStart.withValues(alpha: 0.55),
                  shape: const StadiumBorder(),
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        context.l10n.profileUpdatePassword,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
