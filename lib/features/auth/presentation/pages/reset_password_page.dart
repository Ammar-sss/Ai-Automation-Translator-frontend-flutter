import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/core/util/password_validator.dart';
import 'package:smart_translator_test/core/widgets/auth_password_field.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_header.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_submit_button.dart';

class ResetPasswordPage extends StatefulWidget {
  const new({super.key, this.email = ''});

  final String email;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.email,
  );
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  int _resendCountdown = 60;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    if (widget.email.isNotEmpty) {
      _startResendTimer();
    } else {
      _resendCountdown = 0;
      _canResend = true;
    }
  }

  void _startResendTimer() {
    setState(() {
      _resendCountdown = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCountdown > 1) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _canResend = true;
          _resendCountdown = 0;
        });
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _emailController.dispose();
    _codeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state is AuthLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      bloc.add(
        AuthPasswordResetConfirmed(
          email: _emailController.text.trim().toLowerCase(),
          code: _codeController.text.trim(),
          newPassword: _newPasswordController.text,
        ),
      );
    }
  }

  void _resendCode() {
    if (!_canResend) return;
    final email = _emailController.text.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      showAppSnackBar(
        context,
        context.l10n.authPleaseEnterValidEmail,
        isError: true,
      );
      return;
    }
    context.read<AuthBloc>().add(AuthPasswordResetRequested(email: email));
    _startResendTimer();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (GoRouter.maybeOf(context) != null && context.canPop()) {
                context.pop();
              } else if (GoRouter.maybeOf(context) != null) {
                context.go(AppRoutes.login);
              } else {
                Navigator.of(context).maybePop();
              }
            },
          ),
        ),
        body: SafeArea(
          child: BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthFailure) {
                showAppSnackBar(context, state.message, isError: true);
              } else if (state is AuthPasswordResetSuccess) {
                showAppSnackBar(context, l10n.authPasswordResetSuccess);
                if (GoRouter.maybeOf(context) != null) {
                  context.go(AppRoutes.login);
                } else {
                  Navigator.of(context).maybePop();
                }
              }
            },
            child: Center(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AuthHeader(
                          icon: Icons.password_rounded,
                          title: l10n.authResetPasswordTitle,
                          subtitle: l10n.authResetPasswordSubtitle,
                        ),
                        const SizedBox(height: 28),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return l10n.authPleaseEnterEmail;
                            }
                            if (!val.contains('@')) {
                              return l10n.authPleaseEnterValidEmail;
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: l10n.authEmailLabel,
                            hintText: l10n.authEmailHint,
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _codeController,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.next,
                          maxLength: 6,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: (val) {
                            final trimmed = val?.trim() ?? '';
                            if (!RegExp(r'^\d{6}$').hasMatch(trimmed)) {
                              return l10n.authPleaseEnterResetCode;
                            }
                            return null;
                          },
                          decoration: InputDecoration(
                            labelText: l10n.authResetCodeLabel,
                            hintText: l10n.authResetCodeHint,
                            counterText: '',
                            prefixIcon: const Icon(Icons.pin_outlined),
                          ),
                        ),
                        const SizedBox(height: 16),
                        AuthPasswordField(
                          controller: _newPasswordController,
                          labelText: l10n.authNewPasswordLabel,
                          hintText: l10n.authNewPasswordHint,
                          textInputAction: TextInputAction.next,
                          autofillHints: const [AutofillHints.newPassword],
                          validator: (val) => PasswordValidator.validate(
                            val,
                            emptyMessage: l10n.authPleaseEnterNewPassword,
                            minLengthMessage: l10n.authPasswordMinLength,
                            uppercaseMessage: l10n.authPasswordUppercase,
                            lowercaseMessage: l10n.authPasswordLowercase,
                            digitMessage: l10n.authPasswordDigit,
                            specialCharacterMessage: l10n.authPasswordSpecial,
                            tooLongMessage: l10n.authPasswordTooLong,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AuthPasswordField(
                          controller: _confirmPasswordController,
                          labelText: l10n.authConfirmNewPasswordLabel,
                          hintText: l10n.authConfirmNewPasswordHint,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.newPassword],
                          onSubmitted: (_) => _submit(),
                          validator: (val) {
                            if (val == null || val.isEmpty) {
                              return l10n.authPleaseConfirmNewPassword;
                            }
                            if (val != _newPasswordController.text) {
                              return l10n.authPasswordsDoNotMatch;
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        AuthSubmitButton(
                          label: l10n.authResetPasswordTitle,
                          onPressed: _submit,
                        ),
                        const SizedBox(height: 12),
                        Center(
                          child: TextButton(
                            onPressed: _canResend ? _resendCode : null,
                            child: Text(
                              _canResend
                                  ? l10n.authResendResetCode
                                  : l10n.authResendCodeCountdown(
                                      _resendCountdown,
                                    ),
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _canResend
                                    ? scheme.primary
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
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
