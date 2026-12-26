import 'package:material_ui/material_ui.dart';

import '../theme/practice_theme.dart';

/// Splits [text] around the first case-insensitive match of [needle].
List<InlineSpan> highlightSpans(String text, String needle, TextStyle style) {
  final i = needle.isEmpty
      ? -1
      : text.toLowerCase().indexOf(needle.toLowerCase());
  if (i < 0) return [TextSpan(text: text)];
  return [
    TextSpan(text: text.substring(0, i)),
    TextSpan(text: text.substring(i, i + needle.length), style: style),
    TextSpan(text: text.substring(i + needle.length)),
  ];
}

class PracticeProgressBar extends StatelessWidget {
  const new({super.key, required this.value, this.height = 4});

  final double value;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: SizedBox(
        height: height,
        child: ColoredBox(
          color: p.text.withValues(alpha: 0.08),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [p.orange, p.orangeLight]),
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const new({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? p.stroke),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class PracticeButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.badge,
    this.primary = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final int? badge;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);
    final fg = primary ? p.onAccent : p.text;
    final radius = BorderRadius.circular(16);

    return Material(
      color: primary ? p.orange : p.surfaceHigh,
      surfaceTintColor: Colors.transparent,
      elevation: primary ? 4 : 0,
      shadowColor: primary
          ? p.orange.withValues(alpha: 0.4)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: primary ? BorderSide.none : BorderSide(color: p.stroke),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onPressed,
        child: SizedBox(
          height: 54,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 8),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: primary
                        ? p.onAccent.withValues(alpha: 0.22)
                        : p.orange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    child: Text(
                      '$badge',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: primary ? p.onAccent : p.orange,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Round Again / Got it button with an optional interval hint below the label.
class AnswerButton extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
    this.hint,
  });

  final IconData icon;
  final String label;
  final String? hint;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: primary ? p.orange : p.surfaceHigh,
          surfaceTintColor: Colors.transparent,
          elevation: primary ? 6 : 0,
          shadowColor: primary
              ? p.orange.withValues(alpha: 0.45)
              : Colors.transparent,
          shape: CircleBorder(
            side: primary ? BorderSide.none : BorderSide(color: p.stroke),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 64,
              height: 64,
              child: Icon(
                icon,
                size: 28,
                color: primary ? p.onAccent : p.textDim,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: primary ? p.orange : p.textDim,
          ),
        ),
        SizedBox(
          height: 14,
          child: hint == null
              ? null
              : Text(hint!, style: TextStyle(fontSize: 10, color: p.textDim)),
        ),
      ],
    );
  }
}

class TagChip extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.iconSize = 12,
  });

  final String label;
  final Color color;
  final IconData? icon;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: p.isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: color.withValues(alpha: p.isDark ? 0.35 : 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: iconSize, color: color),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SpeakButton extends StatelessWidget {
  const new({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = PracticePalette.of(context);

    return Material(
      color: p.text.withValues(alpha: p.isDark ? 0.07 : 0.05),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(Icons.volume_up_rounded, size: 18, color: p.textDim),
        ),
      ),
    );
  }
}
