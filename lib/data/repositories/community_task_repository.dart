import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/models/community_task.dart';
import '../lapak_store.dart';

const sampleCommunityTasks = <CommunityTask>[
  CommunityTask(
    id: 'task-1',
    title: 'Konfirmasi pesanan nasi uduk',
    description: 'Pastikan jumlah porsi sebelum pukul 10.00.',
    category: 'Pesanan',
  ),
  CommunityTask(
    id: 'task-2',
    title: 'Antar sayuran ke Bu Rina',
    description: 'Pengantaran dijadwalkan sore ini.',
    category: 'Pengantaran',
  ),
  CommunityTask(
    id: 'task-3',
    title: 'Siapkan peralatan servis',
    description: 'Cek peralatan sebelum menerima panggilan servis.',
    category: 'Layanan',
  ),
  CommunityTask(
    id: 'task-4',
    title: 'Perbarui stok jajanan',
    description: 'Catat stok yang tersedia untuk hari ini.',
    category: 'Lapak',
  ),
  CommunityTask(
    id: 'task-5',
    title: 'Balas pertanyaan warga',
    description: 'Tinjau pesan yang belum dijawab.',
    category: 'Komunikasi',
  ),
];

class CommunityTaskRepository extends ChangeNotifier {
  CommunityTaskRepository({this.store, List<CommunityTask>? initialTasks})
    : _tasks = List.of(initialTasks ?? sampleCommunityTasks);

  static const _storageKey = 'community_tasks_v1';
  final LapakStore? store;
  List<CommunityTask> _tasks;
  bool _isLoading = false;
  bool _hasLoaded = false;
  Future<void>? _loadFuture;
  Object? _error;

  List<CommunityTask> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  Object? get error => _error;
  int get incompleteCount => _tasks.where((task) => !task.isCompleted).length;

  Future<void> load() {
    if (_hasLoaded) return Future<void>.value();
    final activeLoad = _loadFuture;
    if (activeLoad != null) return activeLoad;
    final future = _loadTasks();
    _loadFuture = future;
    return future;
  }

  Future<void> _loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final dataStore = store;
      if (dataStore != null) {
        final storedJson = await dataStore.read(_storageKey);
        if (storedJson == null) {
          await dataStore.write(
            _storageKey,
            jsonEncode(_tasks.map((task) => task.toJson()).toList()),
          );
        } else {
          final Object? decoded = jsonDecode(storedJson);
          if (decoded is! List<Object?>) {
            throw const FormatException('Stored tasks must be a JSON list.');
          }
          _tasks = decoded.map((entry) {
            if (entry is! Map<String, dynamic>) {
              throw const FormatException(
                'Each stored task must be a JSON object.',
              );
            }
            return CommunityTask.fromJson(entry);
          }).toList();
        }
      }
      _hasLoaded = true;
    } on Exception catch (error) {
      _error = error;
    } finally {
      _isLoading = false;
      _loadFuture = null;
      notifyListeners();
    }
  }

  Future<void> setCompleted(String id, bool isCompleted) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) throw StateError('Task "$id" was not found.');

    final updated = List<CommunityTask>.of(_tasks);
    updated[index] = updated[index].copyWith(isCompleted: isCompleted);
    await _persist(updated);
    _tasks = updated;
    _error = null;
    notifyListeners();
  }

  Future<CommunityTask> addTask({
    required String title,
    required String description,
    required String category,
  }) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Task title cannot be empty.');
    }

    final task = CommunityTask(
      id: 'task-${DateTime.now().microsecondsSinceEpoch}',
      title: normalizedTitle,
      description: description.trim(),
      category: category.trim(),
    );
    if (_tasks.any((existing) => existing.id == task.id)) {
      throw StateError('A task with ID "${task.id}" already exists.');
    }

    final updated = [..._tasks, task];
    await _persist(updated);
    _tasks = updated;
    _error = null;
    notifyListeners();
    return task;
  }

  Future<void> deleteTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) throw StateError('Task "$id" was not found.');

    final updated = List<CommunityTask>.of(_tasks)..removeAt(index);
    await _persist(updated);
    _tasks = updated;
    _error = null;
    notifyListeners();
  }

  Future<void> _persist(List<CommunityTask> tasks) async {
    final dataStore = store;
    if (dataStore != null) {
      await dataStore.write(
        _storageKey,
        jsonEncode(tasks.map((task) => task.toJson()).toList()),
      );
    }
  }
}
