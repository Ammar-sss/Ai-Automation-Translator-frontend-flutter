import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/app_snackbar.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_header.dart';
import 'package:smart_translator_test/features/auth/presentation/widgets/auth_submit_button.dart';

class ForgotPasswordPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final bloc = context.read<AuthBloc>();
    if (bloc.state is AuthLoading) return;
    if (_formKey.currentState?.validate() ?? false) {
      bloc.add(
        AuthPasswordResetRequested(
          email: _emailController.text.trim().toLowerCase(),
        ),
      );
    }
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
              } else if (state is AuthPasswordResetCodeSent) {
                showAppSnackBar(context, l10n.authResetCodeSent);
                if (GoRouter.maybeOf(context) != null) {
                  unawaited(
                    context
                        .push<void>(AppRoutes.resetPassword, extra: state.email)
                        .then<void>((_) {}),
                  );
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
                          icon: Icons.lock_reset_rounded,
                          title: l10n.authForgotPasswordTitle,
                          subtitle: l10n.authForgotPasswordSubtitle,
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.done,
                          autofillHints: const [AutofillHints.email],
                          autocorrect: false,
                          onFieldSubmitted: (_) => _submit(),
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
                        const SizedBox(height: 24),
                        AuthSubmitButton(
                          label: l10n.authSendResetCode,
                          onPressed: _submit,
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
