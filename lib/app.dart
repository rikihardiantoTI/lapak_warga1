import 'package:flutter/material.dart';

import 'data/repositories/community_request_repository.dart';
import 'data/repositories/community_info_repository.dart';
import 'data/repositories/community_task_repository.dart';
import 'data/favorite_listings_repository.dart';
import 'data/order_history_repository.dart';
import 'data/profile_repository.dart';
import 'data/repositories/lapak_repository.dart';
import 'data/lapak_store.dart';
import 'config/dependencies.dart';
import 'services/lapak_service.dart';
import 'app/theme/app_theme.dart';
import 'ui/shell/app_shell.dart';

class LapakWargaApp extends StatelessWidget {
  const LapakWargaApp({
    super.key,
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
    return AppDependencies(
      lapakRepository: lapakRepository,
      lapakService: lapakService,
      lapakStore: lapakStore,
      favoriteListingsRepository: favoriteListingsRepository,
      profileRepository: profileRepository,
      orderHistoryRepository: orderHistoryRepository,
      communityInfoRepository: communityInfoRepository,
      communityRequestRepository: communityRequestRepository,
      communityTaskRepository: communityTaskRepository,
      serviceResponseDelay: serviceResponseDelay,
      child: MaterialApp(
        title: 'Lapak Warga',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const AppShell(),
      ),
    );
  }
}
