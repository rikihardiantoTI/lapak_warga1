import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/favorite_listings_repository.dart';
import '../data/lapak_repository.dart';
import '../data/lapak_store.dart';
import '../services/lapak_service.dart';
import '../viewmodels/favorite_listings_view_model.dart';
import '../viewmodels/main_navigation_view_model.dart';

class AppDependencies extends StatelessWidget {
  final Widget child;
  final LapakRepository? lapakRepository;
  final LapakService? lapakService;
  final LapakStore? lapakStore;
  final FavoriteListingsRepository? favoriteListingsRepository;
  final Duration serviceResponseDelay;

  const AppDependencies({
    super.key,
    required this.child,
    this.lapakRepository,
    this.lapakService,
    this.lapakStore,
    this.favoriteListingsRepository,
    this.serviceResponseDelay = const Duration(milliseconds: 500),
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<LapakRepository>(
          create: (_) =>
              lapakRepository ??
              SharedPreferencesLapakRepository(store: lapakStore),
        ),
        Provider<FavoriteListingsRepository>(
          create: (_) =>
              favoriteListingsRepository ??
              LocalFavoriteListingsRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        Provider<LapakService>(
          create: (context) =>
              lapakService ??
              LapakService(
                repository: context.read<LapakRepository>(),
                responseDelay: serviceResponseDelay,
              ),
        ),
        ChangeNotifierProvider<MainNavigationViewModel>(
          create: (context) {
            final viewModel = MainNavigationViewModel(
              service: context.read<LapakService>(),
            );
            unawaited(viewModel.loadLapak());
            return viewModel;
          },
        ),
        ChangeNotifierProvider<FavoriteListingsViewModel>(
          create: (context) {
            final viewModel = FavoriteListingsViewModel(
              repository: context.read<FavoriteListingsRepository>(),
            );
            unawaited(viewModel.load());
            return viewModel;
          },
        ),
      ],
      child: child,
    );
  }
}
