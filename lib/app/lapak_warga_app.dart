import 'package:flutter/material.dart';

import '../data/lapak_repository.dart';
import '../screens/main_navigation_screen.dart';
import '../services/lapak_service.dart';
import 'theme/app_theme.dart';

class LapakWargaApp extends StatelessWidget {
  LapakWargaApp({super.key, LapakService? lapakService})
    : _lapakService =
          lapakService ??
          LapakService(repository: SharedPreferencesLapakRepository());

  final LapakService _lapakService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lapak Warga',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MainNavigationScreen(service: _lapakService),
    );
  }
}
