import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/app_localizations.dart';
import 'routes.dart';
import 'settings/settings_scope.dart';
import 'settings/settings_store.dart';
import 'theme/melobi_theme.dart';

class MelobiApp extends StatelessWidget {
  const MelobiApp({super.key, required this.settings});
  final SettingsStore settings;

  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      store: settings,
      child: Builder(
        builder: (context) {
          final s = SettingsScope.of(context);
          return MaterialApp(
            onGenerateTitle: (c) => AppLocalizations.of(c).appName,
            theme: buildMelobiTheme(),
            locale: Locale(s.language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute: Routes.stage,
            onGenerateRoute: Routes.generate,
          );
        },
      ),
    );
  }
}
