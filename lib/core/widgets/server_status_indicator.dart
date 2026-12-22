import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

import '../network/network_cubit.dart';
import '../network/server_health_cubit.dart';
import 'radio_wave_dot.dart';

/// Each state owns one colour from the app palette, so the button reads at a
/// glance without text: grey = offline, teal = online, amber = waking,
/// red = needs attention.
class ServerStatusIndicator extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return BlocBuilder<NetworkCubit, NetworkState>(
      buildWhen: (previous, current) =>
          (previous is NetworkDisconnected) != (current is NetworkDisconnected),
      builder: (context, networkState) {
        final scheme = Theme.of(context).colorScheme;

        if (networkState is NetworkDisconnected) {
          return _StatusButton(
            tooltip: l10n.offline,
            color: scheme.onSurfaceVariant,
            onTap: null,
            child: Lottie.asset(
              'assets/animations/wifi_off.json',
              width: 20,
              height: 20,
              delegates: _tint(scheme.onSurfaceVariant),
            ),
          );
        }

        return BlocBuilder<ServerHealthCubit, ServerHealthState>(
          builder: (context, state) {
            final isWakingUp = state is ServerWakingUp;
            final isAwake = state is ServerAwake;

            void wake() =>
                context.read<ServerHealthCubit>().wakeServer(force: true);

            if (isAwake) {
              return _StatusButton(
                tooltip: l10n.online,
                color: scheme.secondary,
                onTap: wake,
                child: RadioWaveDot(
                  color: scheme.secondary,
                  size: 8,
                  maxScale: 2.2,
                ),
              );
            } else if (isWakingUp) {
              return _StatusButton(
                tooltip: l10n.wakingUp,
                color: scheme.tertiary,
                onTap: wake,
                child: Lottie.asset(
                  'assets/animations/system-outline-4022-spinner-half-circles-hover-pinch.json',
                  width: 25,
                  height: 25,
                  delegates: _tint(scheme.tertiary),
                ),
              );
            } else {
              return _StatusButton(
                tooltip: l10n.wakeServer,
                color: scheme.error,
                onTap: wake,
                child: Lottie.asset(
                  'assets/animations/system-solid-260-warning-circle-hover-pinch.json',
                  width: 26,
                  height: 26,
                  delegates: _tint(scheme.error),
                ),
              );
            }
          },
        );
      },
    );
  }

  static LottieDelegates _tint(Color color) => LottieDelegates(
    values: [
      ValueDelegate.colorFilter([
        '**',
      ], value: ColorFilter.mode(color, BlendMode.srcIn)),
    ],
  );
}

class _StatusButton extends StatelessWidget {
  const new({
    required this.tooltip,
    required this.color,
    required this.child,
    required this.onTap,
  });

  final String tooltip;
  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // A translucent wash of the state colour with a thin ring of the same
    // colour: it sits on both the white and the purple-black backgrounds
    // without needing a solid surface colour.
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color.withValues(alpha: 0.14),
        shape: CircleBorder(
          side: BorderSide(color: color.withValues(alpha: 0.38), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: color.withValues(alpha: 0.22),
          highlightColor: color.withValues(alpha: 0.10),
          child: SizedBox(width: 36, height: 36, child: Center(child: child)),
        ),
      ),
    );
  }
}
