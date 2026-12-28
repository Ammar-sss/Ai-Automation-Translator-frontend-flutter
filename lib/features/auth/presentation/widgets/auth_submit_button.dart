import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/theme/app_style.dart';
import 'package:smart_translator_test/features/auth/presentation/controller/auth_bloc.dart';

/// Primary action button. It rebuilds only when the loading flag flips.
class AuthSubmitButton extends StatelessWidget {
  const new({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AuthBloc, AuthState, bool>(
      selector: (state) => state is AuthLoading || state is AuthLogoutLoading,
      builder: (context, isLoading) {
        return FilledButton(
          onPressed: isLoading ? null : onPressed,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: heroStart,
            foregroundColor: Colors.white,
            disabledBackgroundColor: heroStart.withValues(alpha: 0.55),
            shape: const StadiumBorder(),
          ),
          child: isLoading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    semanticsLabel: 'Loading',
                    color: Colors.white,
                  ),
                )
              : Text(
                  label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        );
      },
    );
  }
}
