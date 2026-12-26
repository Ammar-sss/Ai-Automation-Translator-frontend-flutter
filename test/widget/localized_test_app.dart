import 'package:material_ui/material_ui.dart';
import 'package:smart_translator_test/l10n/app_localizations.dart';

class LocalizedTestApp extends StatelessWidget {
  const new({super.key, required this.home, this.locale = const Locale('en')});

  final Widget home;
  final Locale locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: locale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );
  }
}
