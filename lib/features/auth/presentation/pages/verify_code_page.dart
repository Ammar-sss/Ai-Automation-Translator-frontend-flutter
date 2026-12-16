import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_translator_test/core/route/app_routes.dart';
import 'package:smart_translator_test/core/util/responsive.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';

class VerifyCodePage extends StatefulWidget {
  final String email;

  const VerifyCodePage({super.key, required this.email});

  @override
  State<VerifyCodePage> createState() => _VerifyCodePageState();
}

class _VerifyCodePageState extends State<VerifyCodePage> {
  static const int _codeLength = 6;
  final List<TextEditingController> _controllers = List.generate(
    _codeLength,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    _codeLength,
    (_) => FocusNode(),
  );
  final List<FocusNode> _listenerFocusNodes = List.generate(
    _codeLength,
    (_) => FocusNode(),
  );

  int _resendCountdown = 60;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  void _startResendTimer() {
    setState(() {
      _resendCountdown = 60;
      _canResend = false;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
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
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    for (final node in _listenerFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _fullCode =>
      _controllers.map((controller) => controller.text.trim()).join();

  void _submitCode() {
    final code = _fullCode;
    if (code.length < _codeLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Please enter all $_codeLength digits'),
          backgroundColor: Theme.of(context).colorScheme.error,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    context.read<AuthBloc>().add(
      AuthVerifyCodeRequested(email: widget.email, code: code),
    );
  }

  void _resendCode() {
    if (!_canResend) return;
    context.read<AuthBloc>().add(AuthResendCodeRequested(email: widget.email));
    _startResendTimer();
  }

  void _onDigitChanged(int index, String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 2 || (digits.length == 2 && index == 0)) {
      // Handle paste (e.g. 6-digit OTP copied from email/clipboard)
      for (int i = 0; i < _codeLength; i++) {
        _controllers[i].text = i < digits.length ? digits[i] : '';
      }
      if (digits.length >= _codeLength) {
        _focusNodes[_codeLength - 1].unfocus();
        _submitCode();
      } else {
        _focusNodes[digits.length.clamp(0, _codeLength - 1)].requestFocus();
      }
      return;
    }

    if (digits.length > 1) {
      // Keep the newly entered digit when typing over an already-filled box.
      final latestDigit = digits[digits.length - 1];
      _controllers[index].value = TextEditingValue(
        text: latestDigit,
        selection: const TextSelection.collapsed(offset: 1),
      );
    }

    if (digits.isNotEmpty) {
      if (index < _codeLength - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
        if (_fullCode.length == _codeLength) {
          _submitCode();
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_rounded,
            size: context.sp(22, min: 20, max: 26),
          ),
          onPressed: () {
            if (GoRouter.maybeOf(context) != null) {
              context.go(AppRoutes.login);
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(state.message),
                  backgroundColor: scheme.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            } else if (state is AuthVerificationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: const Text(
                    'Account created and verified successfully! Please sign in.',
                  ),
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
              if (GoRouter.maybeOf(context) != null) {
                context.go(AppRoutes.login);
              } else {
                Navigator.of(context).maybePop();
              }
            } else if (state is AuthCodeResent) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: const Text(
                    'Verification code resent to your email!',
                  ),
                  backgroundColor: scheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            final bool isLoading = state is AuthLoading;

            return Center(
              child: SingleChildScrollView(
                padding: context.screenPadding,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.isTablet ? 440 : double.infinity,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: scheme.primaryContainer.withValues(
                              alpha: 0.7,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.mark_email_read_rounded,
                            size: context.sp(44, min: 32, max: 56),
                            color: scheme.primary,
                          ),
                        ),
                      ),
                      SizedBox(height: context.hp(2)),
                      Text(
                        "Verify Email",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.sp(28, min: 22, max: 32),
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: context.hp(1)),
                      Text(
                        "We sent a 6-digit verification code to\n${widget.email}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: context.sp(15, min: 13, max: 17),
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      SizedBox(height: context.hp(4)),

                      // 6 Digit PIN Boxes
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: List.generate(_codeLength, (index) {
                          return SizedBox(
                            width: context.isTablet ? 56 : 46,
                            child: KeyboardListener(
                              focusNode: _listenerFocusNodes[index],
                              onKeyEvent: (event) {
                                if (event is KeyDownEvent &&
                                    event.logicalKey ==
                                        LogicalKeyboardKey.backspace) {
                                  if (_controllers[index].text.isEmpty &&
                                      index > 0) {
                                    _focusNodes[index - 1].requestFocus();
                                    _controllers[index - 1].clear();
                                  }
                                }
                              },
                              child: TextField(
                                controller: _controllers[index],
                                focusNode: _focusNodes[index],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                autofillHints: index == 0
                                    ? const [AutofillHints.oneTimeCode]
                                    : null,
                                style: TextStyle(
                                  fontSize: context.sp(22, min: 18, max: 26),
                                  fontWeight: FontWeight.bold,
                                ),
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: scheme.primary,
                                      width: 2,
                                    ),
                                  ),
                                ),
                                onChanged: (value) =>
                                    _onDigitChanged(index, value),
                              ),
                            ),
                          );
                        }),
                      ),

                      SizedBox(height: context.hp(4)),

                      // Verify Button
                      FilledButton(
                        onPressed: isLoading ? null : _submitCode,
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            vertical: context.hp(1.8).clamp(14.0, 20.0),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: isLoading
                            ? SizedBox(
                                height: context.sp(20),
                                width: context.sp(20),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: scheme.onPrimary,
                                ),
                              )
                            : Text(
                                "Verify Code",
                                style: TextStyle(
                                  fontSize: context.sp(16, min: 14, max: 18),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),

                      SizedBox(height: context.hp(3)),

                      // Resend code option
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            "Didn't receive the code? ",
                            style: TextStyle(
                              fontSize: context.sp(14, min: 12, max: 16),
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          TextButton(
                            onPressed: _canResend && !isLoading
                                ? _resendCode
                                : null,
                            child: Text(
                              _canResend
                                  ? "Resend Code"
                                  : "Resend in ${_resendCountdown}s",
                              style: TextStyle(
                                fontSize: context.sp(14, min: 12, max: 16),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
