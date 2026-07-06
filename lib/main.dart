import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

void main() {
  runApp(const BukgeukseongApp());
}

class BukgeukseongApp extends StatelessWidget {
  const BukgeukseongApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '북극성',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: const SplashScreen(),
    );
  }
}
