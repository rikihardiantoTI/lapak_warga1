import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/lapak_store.dart';
import 'package:lapak_warga/data/repositories/community_task_repository.dart';

void main() {
  test(
    'concurrent loads share one seed operation and persist task state',
    () async {
      final store = _MemoryLapakStore();
      final repository = CommunityTaskRepository(store: store);

      final firstLoad = repository.load();
      final secondLoad = repository.load();
      expect(identical(firstLoad, secondLoad), isTrue);
      await firstLoad;
      expect(repository.tasks, hasLength(5));
      expect(repository.incompleteCount, 5);

      await repository.setCompleted(repository.tasks.first.id, true);
      expect(repository.incompleteCount, 4);

      final restarted = CommunityTaskRepository(store: store);
      await restarted.load();
      expect(restarted.incompleteCount, 4);
      expect(restarted.tasks.first.isCompleted, isTrue);
    },
  );

  test(
    'custom lapak tasks can be created and removed from local storage',
    () async {
      final store = _MemoryLapakStore();
      final repository = CommunityTaskRepository(
        store: store,
        initialTasks: const [],
      );
      await repository.load();

      final task = await repository.addTask(
        title: '  Foto produk baru  ',
        description: 'Perbarui katalog lapak.',
        category: 'Produk',
      );
      expect(task.title, 'Foto produk baru');

      final restarted = CommunityTaskRepository(store: store);
      await restarted.load();
      expect(restarted.tasks.single.toJson(), task.toJson());

      await restarted.deleteTask(task.id);
      final afterDelete = CommunityTaskRepository(store: store);
      await afterDelete.load();
      expect(afterDelete.tasks, isEmpty);
    },
  );
}

class _MemoryLapakStore implements LapakStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}
