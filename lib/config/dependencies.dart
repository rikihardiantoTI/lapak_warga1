import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../data/favorite_listings_repository.dart';
import '../data/lapak_store.dart';
import '../data/order_history_repository.dart';
import '../data/profile_repository.dart';
import '../data/repositories/community_info_repository.dart';
import '../data/repositories/community_request_repository.dart';
import '../data/repositories/community_task_repository.dart';
import '../data/repositories/lapak_repository.dart';
import '../data/services/lapak_warga_service.dart';
import '../services/lapak_service.dart';
import '../ui/community_info/community_info_view_model.dart';
import '../ui/home/home_view_model.dart';
import '../ui/listings/listing_categories_view_model.dart';
import '../ui/tasks/tasks_view_model.dart';
import '../viewmodels/favorite_listings_view_model.dart';
import '../viewmodels/main_navigation_view_model.dart';

class AppDependencies extends StatelessWidget {
  const AppDependencies({
    super.key,
    required this.child,
    this.lapakRepository,
    this.lapakService,
    this.lapakStore,
    this.favoriteListingsRepository,
    this.profileRepository,
    this.orderHistoryRepository,
    this.communityInfoRepository,
    this.communityRequestRepository,
    this.communityTaskRepository,
    this.serviceResponseDelay = const Duration(milliseconds: 500),
  });

  final Widget child;
  final LapakRepository? lapakRepository;
  final LapakService? lapakService;
  final LapakStore? lapakStore;
  final FavoriteListingsRepository? favoriteListingsRepository;
  final ProfileRepository? profileRepository;
  final OrderHistoryRepository? orderHistoryRepository;
  final CommunityInfoRepository? communityInfoRepository;
  final CommunityRequestRepository? communityRequestRepository;
  final CommunityTaskRepository? communityTaskRepository;
  final Duration serviceResponseDelay;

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
        Provider<ProfileRepository>(
          create: (_) =>
              profileRepository ??
              LocalProfileRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        Provider<OrderHistoryRepository>(
          create: (_) =>
              orderHistoryRepository ??
              LocalOrderHistoryRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        Provider<CommunityInfoRepository>(
          create: (_) =>
              communityInfoRepository ??
              LocalCommunityInfoRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        Provider<CommunityRequestRepository>(
          create: (_) =>
              communityRequestRepository ??
              LocalCommunityRequestRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        ChangeNotifierProvider<CommunityTaskRepository>(
          create: (_) =>
              communityTaskRepository ??
              CommunityTaskRepository(
                store: lapakStore ?? SharedPreferencesLapakStore(),
              ),
        ),
        Provider<LapakWargaService>(
          create: (context) => LapakWargaService(
            lapakRepository: context.read<LapakRepository>(),
            taskRepository: context.read<CommunityTaskRepository>(),
            communityInfoRepository: context.read<CommunityInfoRepository>(),
            responseDelay: serviceResponseDelay,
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
        ChangeNotifierProvider<HomeViewModel>(
          create: (context) {
            final viewModel = HomeViewModel(
              service: context.read<LapakWargaService>(),
            );
            unawaited(viewModel.load());
            return viewModel;
          },
        ),
        ChangeNotifierProvider<ListingCategoriesViewModel>(
          create: (context) {
            final viewModel = ListingCategoriesViewModel(
              service: context.read<LapakWargaService>(),
            );
            unawaited(viewModel.load());
            return viewModel;
          },
        ),
        ChangeNotifierProvider<TasksViewModel>(
          create: (context) {
            final viewModel = TasksViewModel(
              service: context.read<LapakWargaService>(),
              repository: context.read<CommunityTaskRepository>(),
            );
            unawaited(viewModel.load());
            return viewModel;
          },
        ),
        ChangeNotifierProvider<CommunityInfoViewModel>(
          create: (context) {
            final viewModel = CommunityInfoViewModel(
              service: context.read<LapakWargaService>(),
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
