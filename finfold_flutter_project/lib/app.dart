import 'package:flutter/material.dart';
import 'state/app_controller.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

class FinfoldApp extends StatelessWidget {
  final AppController controller;
  const FinfoldApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Finfold',
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: controller.isDark ? ThemeMode.dark : ThemeMode.light,
        home: controller.isLoggedIn
            ? MainShell(controller: controller)
            : controller.hasSeenSplash
                ? AuthScreen(controller: controller)
                : SplashScreen(controller: controller),
      ),
    );
  }
}
