import 'package:flutter/material.dart';

import '../data/favorite_listings_repository.dart';
import '../data/lapak_repository.dart';
import '../data/lapak_store.dart';
import '../di/app_dependencies.dart';
import '../screens/main_navigation_screen.dart';
import '../services/lapak_service.dart';
import 'theme/app_theme.dart';

class LapakWargaApp extends StatelessWidget {
  const LapakWargaApp({
    super.key,
    this.lapakRepository,
    this.lapakService,
    this.lapakStore,
    this.favoriteListingsRepository,
    this.serviceResponseDelay = const Duration(milliseconds: 500),
  });

  final LapakRepository? lapakRepository;
  final LapakService? lapakService;
  final LapakStore? lapakStore;
  final FavoriteListingsRepository? favoriteListingsRepository;
  final Duration serviceResponseDelay;

  @override
  Widget build(BuildContext context) {
    return AppDependencies(
      lapakRepository: lapakRepository,
      lapakService: lapakService,
      lapakStore: lapakStore,
      favoriteListingsRepository: favoriteListingsRepository,
      serviceResponseDelay: serviceResponseDelay,
      child: MaterialApp(
        title: 'Lapak Warga',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MainNavigationScreen(),
      ),
    );
  }
}
