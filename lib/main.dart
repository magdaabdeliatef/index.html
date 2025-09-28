import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:dreamflow_app/theme.dart';
import 'package:dreamflow_app/screens/home_screen.dart';
import 'package:dreamflow_app/screens/auth_landing_screen.dart';
import 'package:dreamflow_app/screens/intro_screen.dart';

void main() {
  runApp(const CareHomeApp());
}

class CareHomeApp extends StatelessWidget {
  const CareHomeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'خط نجاة',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      locale: const Locale('ar', 'SA'),
      supportedLocales: const [
        Locale('ar', 'SA'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const IntroScreen(),
    );
  }
}
