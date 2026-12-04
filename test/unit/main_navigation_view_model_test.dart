import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/models/lapak_model.dart';
import 'package:lapak_warga/services/lapak_service.dart';
import 'package:lapak_warga/viewmodels/main_navigation_view_model.dart';

void main() {
  group('MainNavigationViewModel', () {
    test('publishes loading and loaded state to listeners', () async {
      final viewModel = MainNavigationViewModel(
        service: LapakService(
          repository: InMemoryLapakRepository(),
          responseDelay: Duration.zero,
        ),
      );
      var notificationCount = 0;
      viewModel.addListener(() => notificationCount++);

      final loading = viewModel.loadLapak();

      expect(viewModel.isLoading, isTrue);
      await loading;

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.loadError, isNull);
      expect(viewModel.items, hasLength(sampleLapakItems.length));
      expect(notificationCount, greaterThanOrEqualTo(2));
      viewModel.dispose();
    });

    test('captures load errors for the UI to render', () async {
      final viewModel = MainNavigationViewModel(
        service: LapakService(
          repository: _FailingLapakRepository(),
          responseDelay: Duration.zero,
        ),
      );

      await viewModel.loadLapak();

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.loadError, isA<Exception>());
      viewModel.dispose();
    });

    test(
      'updates selected tab and adds listings through the service',
      () async {
        final viewModel = MainNavigationViewModel(
          service: LapakService(
            repository: InMemoryLapakRepository(),
            responseDelay: Duration.zero,
          ),
        );
        await viewModel.loadLapak();

        viewModel.selectTab(2);
        expect(viewModel.selectedIndex, 2);

        final newListing = sampleLapakItems.first.copyWith(id: 'view-model');
        await viewModel.addLapak(newListing);

        expect(viewModel.selectedIndex, 0);
        expect(viewModel.items.first, same(newListing));
        expect(viewModel.isSavingListing, isFalse);
        expect(viewModel.saveError, isNull);
        viewModel.dispose();
      },
    );
  });
}

class _FailingLapakRepository implements LapakRepository {
  @override
  Future<List<LapakItem>> getAll() async {
    throw Exception('Repository unavailable');
  }

  @override
  Future<LapakItem?> getById(String id) async => null;

  @override
  Future<void> add(LapakItem item) async {}

  @override
  Future<void> update(LapakItem item) async {}

  @override
  Future<void> delete(String id) async {}
}
