import 'package:flutter/widgets.dart';

/// Helper to determine if a language code or text is Right-to-Left (Arabic, Kurdish, Persian, Urdu, etc.)
bool isRtlText(String? langCode, String text) {
  if (langCode != null) {
    final lower = langCode.trim().toLowerCase();
    if (lower.startsWith('ar') ||
        lower.startsWith('ckb') ||
        lower.startsWith('kmr') ||
        lower.startsWith('fa') ||
        lower.startsWith('ur') ||
        lower.startsWith('he') ||
        lower.contains('arabic') ||
        lower.contains('kurdish')) {
      return true;
    }
  }
  return text.isNotEmpty &&
      text.codeUnits.any(
        (c) =>
            (c >= 0x0600 && c <= 0x06FF) || // Arabic
            (c >= 0x0750 && c <= 0x077F) || // Arabic Supplement
            (c >= 0xFB50 && c <= 0xFDFF) || // Arabic Presentation Forms-A
            (c >= 0xFE70 && c <= 0xFEFF), // Arabic Presentation Forms-B
      );
}

/// Wraps child in appropriate [Directionality] for RTL support.
Widget wrapRtl({
  required String? langCode,
  required String text,
  required Widget child,
}) {
  final rtl = isRtlText(langCode, text);
  return Directionality(
    textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
    child: child,
  );
}
