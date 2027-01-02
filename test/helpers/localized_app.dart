import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:productive_muslim/l10n/app_localizations.dart';
import 'package:productive_muslim/shared/theme/app_theme.dart';

/// The app's own theme and languages around a page under test.
Widget localizedApp({
  required Widget home,
  TransitionBuilder? builder,
  Locale locale = const Locale('en'),
  ThemeMode themeMode = ThemeMode.light,
}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: builder,
      home: home,
    );

Widget localizedRouterApp({
  required RouterConfig<Object> routerConfig,
  TransitionBuilder? builder,
  Locale locale = const Locale('en'),
}) =>
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      builder: builder,
      routerConfig: routerConfig,
    );

/// Gives the test window a phone's size, in logical pixels.
void useScreen(WidgetTester tester, [Size size = const Size(390, 844)]) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
