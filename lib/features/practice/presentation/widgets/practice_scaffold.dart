import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/core/extensions/l10n_extension.dart';

/// Shared frame for every practice screen: close button, centered title and a
/// readable maximum width on tablets and desktop.
class PracticeScaffold extends StatelessWidget {
  const new({
    super.key,
    required this.title,
    required this.onClose,
    required this.child,
    this.closeTooltip,
  });

  final String title;
  final VoidCallback onClose;
  final String? closeTooltip;
  final Widget child;

  static const double maxContentWidth = 560;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: closeTooltip ?? context.l10n.close,
          onPressed: onClose,
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: child,
          ),
        ),
      ),
    );
  }
}
