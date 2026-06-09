import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'themes/app_themes.dart';
import 'screens/tela_login.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const SmartCashApp(),
    ),
  );
}

class SmartCashApp extends StatelessWidget {
  const SmartCashApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'SmartCash',
      theme: AppThemes.lightTheme,
      darkTheme: AppThemes.darkTheme,
      themeMode: themeProvider.themeMode, // ESSENCIAL
      home: TelaLogin(),
      debugShowCheckedModeBanner: false,
    );
  }
}
