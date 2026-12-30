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
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_footer_prompt.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_header.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_submit_button.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/social_sign_in_buttons.dart';

class RegisterPage extends StatefulWidget {
  const new({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.login);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state is AuthLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      bloc.add(
        AuthRegisterRequested(
          username: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
    }
  }

  String? _validatePassword(String? val) {
    final l10n = context.l10n;
    return PasswordValidator.validate(
      val,
      emptyMessage: l10n.authCreatePasswordEmpty,
      minLengthMessage: l10n.authPasswordMinLength,
      uppercaseMessage: l10n.authPasswordUppercase,
      lowercaseMessage: l10n.authPasswordLowercase,
      digitMessage: l10n.authPasswordDigit,
      specialCharacterMessage: l10n.authPasswordSpecial,
      tooLongMessage: l10n.authPasswordTooLong,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          scrolledUnderElevation: 0,
          leading: IconButton(
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _goToLogin,
          ),
        ),
        body: SafeArea(
          child: BlocListener<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthFailure) {
                showAppSnackBar(
                  context,
                  state.errorCode == 'ACCOUNT_LINK_REQUIRED'
                      ? l10n.authAccountLinkRequired
                      : state.message,
                  isError: true,
                );
              } else if (state is AuthCodeRequired) {
                if (GoRouter.maybeOf(context) != null) {
                  context.go(AppRoutes.verifyCode, extra: state.email);
                }
              } else if (state is AuthRegistrationSuccess) {
                showAppSnackBar(context, l10n.authAccountCreatedSignIn);
                _goToLogin();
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
                  child: AutofillGroup(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthHeader(
                            icon: Icons.person_add_alt_1_rounded,
                            title: l10n.authCreateAccount,
                            subtitle: l10n.authRegisterSubtitle,
                          ),
                          const SizedBox(height: 32),
                          TextFormField(
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            textCapitalization: TextCapitalization.words,
                            autofillHints: const [AutofillHints.name],
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return l10n.authPleaseEnterFullName;
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              labelText: l10n.authFullNameLabel,
                              hintText: l10n.authFullNameHint,
                              prefixIcon: const Icon(Icons.person_outline),
                            ),
                          ),
                          const SizedBox(height: 16),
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
                          AuthPasswordField(
                            controller: _passwordController,
                            labelText: l10n.authPasswordLabel,
                            hintText: l10n.authCreatePasswordHint,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.newPassword],
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 16),
                          AuthPasswordField(
                            controller: _confirmPasswordController,
                            labelText: l10n.authConfirmPasswordLabel,
                            hintText: l10n.authConfirmPasswordHint,
                            textInputAction: TextInputAction.done,
                            autofillHints: const [AutofillHints.newPassword],
                            onSubmitted: (_) => _submit(),
                            validator: (val) {
                              if (val == null || val.isEmpty) {
                                return l10n.authPleaseConfirmPassword;
                              }
                              if (val != _passwordController.text) {
                                return l10n.authPasswordsDoNotMatch;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 24),
                          AuthSubmitButton(
                            label: l10n.authRegister,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 24),
                          const SocialSignInButtons(),
                          const SizedBox(height: 16),
                          AuthFooterPrompt(
                            prompt: l10n.authAlreadyHaveAccountPrompt,
                            actionLabel: l10n.authLogin,
                            onPressed: () => context.go(AppRoutes.login),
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
      ),
    );
  }
}
