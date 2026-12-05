import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/app_theme.dart';

class CampusLifeApp extends ConsumerWidget {
  const CampusLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final isFa = settings.locale.languageCode == 'fa';

    return MaterialApp.router(
      title: 'CampusLife',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light, isFa: isFa),
      darkTheme: AppTheme.build(Brightness.dark, isFa: isFa),
      themeMode: settings.themeMode,
      // Text direction (RTL / LTR) follows the locale automatically.
      locale: settings.locale,
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
