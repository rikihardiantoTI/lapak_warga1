import 'package:flutter/material.dart';

import '../data/lapak_repository.dart';
import '../screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';

class LapakWargaApp extends StatelessWidget {
  LapakWargaApp({super.key, LapakRepository? lapakRepository})
    : _lapakRepository = lapakRepository ?? InMemoryLapakRepository();

  final LapakRepository _lapakRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lapak Warga',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: MainNavigationScreen(repository: _lapakRepository),
    );
  }
}
