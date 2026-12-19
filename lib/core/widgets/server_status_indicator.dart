import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

import '../network/network_cubit.dart';
import '../network/server_health_cubit.dart';
import 'pulsing_dot.dart';
import 'radio_wave_dot.dart';

class ServerStatusIndicator extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;

    return BlocBuilder<NetworkCubit, NetworkState>(
      buildWhen: (previous, current) =>
          (previous is NetworkDisconnected) != (current is NetworkDisconnected),
      builder: (context, networkState) {
        if (networkState is NetworkDisconnected) {
          return _StatusPill(
            dotColor: Colors.black,
            text: l10n.offline,
            isLoading: false,
            isAwake: false,
            onTap: null,
          );
        }

        return BlocBuilder<ServerHealthCubit, ServerHealthState>(
          builder: (context, state) {
            final isWakingUp = state is ServerWakingUp;
            final isAwake = state is ServerAwake;

            final Color dotColor;
            final String text;
            if (isAwake) {
              dotColor = Colors.green;
              text = l10n.online;
            } else if (isWakingUp) {
              dotColor = Colors.amber;
              text = l10n.wakingUp;
            } else {
              dotColor = scheme.error;
              text = l10n.wakeServer;
            }

            return _StatusPill(
              dotColor: dotColor,
              text: text,
              isLoading: isWakingUp,
              isAwake: isAwake,
              onTap: () =>
                  context.read<ServerHealthCubit>().wakeServer(force: true),
            );
          },
        );
      },
    );
  }
}

class _StatusPill extends StatelessWidget {
  const new({
    required this.dotColor,
    required this.text,
    required this.isLoading,
    required this.isAwake,
    required this.onTap,
  });

  final Color dotColor;
  final String text;
  final bool isLoading;
  final bool isAwake;
  final VoidCallback? onTap;

  Widget _buildDot() {
    if (isAwake) {
      return RadioWaveDot(
        key: ValueKey('dot-awake-$text'),
        color: Colors.green,
        size: 7,
        maxScale: 2.2,
      );
    }
    if (isLoading) {
      return PulsingDot(
        key: ValueKey('dot-loading-$text'),
        color: Colors.amber,
        size: 7,
        minSize: 0.7,
        maxSize: 1.4,
        duration: const Duration(milliseconds: 700),
      );
    }
    if (dotColor == Colors.black) {
      return Container(
        key: const ValueKey('dot-offline'),
        width: 7,
        height: 7,
        decoration: const BoxDecoration(
          color: Colors.grey,
          shape: BoxShape.circle,
        ),
      );
    }
    return PulsingDot(
      key: ValueKey('dot-sleeping-$text'),
      color: dotColor,
      size: 7,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: onTap != null,
      label: context.l10n.serverStatusLabel(text),
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: Center(child: _buildDot()),
                ),
                const SizedBox(width: 6),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    text,
                    key: ValueKey(text),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
