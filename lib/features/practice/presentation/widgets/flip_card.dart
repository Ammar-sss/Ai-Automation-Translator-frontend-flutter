import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Rotates between [front] and [back] as [animation] runs from 0 to 1.
///
/// Both faces are built by the parent, so the per-frame builder only swaps
/// which one is mounted and updates the transform. The face sits behind a
/// [RepaintBoundary], which lets the engine rotate a cached layer instead of
/// repainting the card on every frame.
class FlipCard extends StatelessWidget {
  const new({
    super.key,
    required this.animation,
    required this.front,
    required this.back,
  });

  final Animation<double> animation;
  final Widget front;
  final Widget back;

  static final Matrix4 _mirror = Matrix4.rotationY(math.pi);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final angle = animation.value * math.pi;
        final showBack = angle >= math.pi / 2;

        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          child: RepaintBoundary(
            child: showBack
                ? Transform(
                    alignment: Alignment.center,
                    transform: _mirror,
                    child: back,
                  )
                : front,
          ),
        );
      },
    );
  }
}
