part of '../pages/home.dart';

// ---------------------------------------------------------------------------
// Shared design tokens
//
// One saturated violet block (the word of the day) is the loud element on the
// page. Everything else is a quiet, tinted surface that sits on the app's
// purple-black / white-lavender background in both themes.
// ---------------------------------------------------------------------------

/// Letter-spacing breaks Arabic letter joining, so only apply it elsewhere.
double _tracking(BuildContext context, double value) =>
    Localizations.localeOf(context).languageCode == 'ar' ? 0 : value;

/// Translucent panel used by every non-hero card. [tint] adds a faint wash of
/// an accent colour so the three accents (violet, teal, amber) stay readable.
class _Panel extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final baseDecoration = panelDecoration(context, radius: radius);
    final accent = tint;
    final shape = BorderRadius.circular(radius);

    final fill = accent == null
        ? baseDecoration.color!
        : Color.alphaBlend(
            accent.withValues(
              alpha: Theme.of(context).brightness == Brightness.dark
                  ? 0.1
                  : 0.08,
            ),
            baseDecoration.color!,
          );
    final border = accent == null
        ? baseDecoration.border
        : Border.all(
            color: Color.alphaBlend(
              accent.withValues(alpha: 0.22),
              panelBorder(context),
            ),
          );

    return DecoratedBox(
      decoration: baseDecoration.copyWith(color: fill, border: border),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: shape,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        letterSpacing: _tracking(context, -0.3),
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: _Panel(
        radius: 20,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 26,
              color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
