import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_store.dart';
import 'package:lapak_warga/data/repositories/community_info_repository.dart';
import 'package:lapak_warga/data/repositories/community_task_repository.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';
import 'package:lapak_warga/data/services/lapak_warga_service.dart';
import 'package:lapak_warga/domain/models/community_info.dart';
import 'package:lapak_warga/ui/community_info/community_info_view_model.dart';

void main() {
  test('information JSON round-trip validates required fields', () {
    final information = _information();
    final restored = CommunityInfo.fromJson(information.toJson());

    expect(restored.toJson(), information.toJson());
    expect(
      () => CommunityInfo.fromJson({...information.toJson(), 'title': 42}),
      throwsFormatException,
    );
  });

  group('LocalCommunityInfoRepository', () {
    test('persists information across repository instances', () async {
      final store = _MemoryLapakStore();
      final repository = LocalCommunityInfoRepository(store: store);
      final information = _information();

      expect(await repository.getAll(), isEmpty);
      await repository.saveAll([information]);

      final restarted = LocalCommunityInfoRepository(store: store);
      expect((await restarted.getAll()).single.toJson(), information.toJson());
    });

    test('rejects malformed stored data without replacing it', () async {
      final store = _MemoryLapakStore()
        ..values['community_info_v1'] = '{"broken":true}';
      final repository = LocalCommunityInfoRepository(store: store);

      await expectLater(repository.getAll(), throwsFormatException);
      expect(store.values['community_info_v1'], '{"broken":true}');
    });
  });

  test(
    'view model loads samples and saves new information via service',
    () async {
      final repository = InMemoryCommunityInfoRepository();
      final service = LapakWargaService(
        lapakRepository: InMemoryLapakRepository(initialItems: []),
        taskRepository: CommunityTaskRepository(initialTasks: []),
        communityInfoRepository: repository,
        responseDelay: Duration.zero,
      );
      final viewModel = CommunityInfoViewModel(service: service);

      await viewModel.load();
      expect(viewModel.items, hasLength(5));

      final information = _information();
      expect(await viewModel.add(information), isTrue);
      expect(viewModel.items.first.id, information.id);
      expect((await repository.getAll()).first.toJson(), information.toJson());
      expect(viewModel.error, isNull);
      viewModel.dispose();
    },
  );
}

CommunityInfo _information() => CommunityInfo(
  id: 'info-test',
  title: 'Jadwal ronda malam',
  description: 'Berkumpul di pos ronda pukul 20.00.',
  category: 'Info RW',
  publisher: 'Budi Santoso',
  publishedAt: DateTime(2026, 12, 4),
);

class _MemoryLapakStore implements LapakStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
