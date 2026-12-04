import 'package:flutter/foundation.dart';

import '../../data/repositories/community_task_repository.dart';
import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/community_task.dart';
import '../../domain/models/lapak_item.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required this.service, required this.taskRepository}) {
    taskRepository.addListener(_handleTaskChanges);
  }

  final LapakWargaService service;
  final CommunityTaskRepository taskRepository;
  List<LapakItem> _listings = const [];
  List<CommunityTask> _tasks = const [];
  bool isLoading = true;
  Object? error;
  bool _isDisposed = false;

  List<LapakItem> get listings => _listings;
  List<CommunityTask> get incompleteTasks =>
      _tasks.where((task) => !task.isCompleted).toList();

  Future<void> setTaskCompleted(CommunityTask task, bool isCompleted) async {
    if (_isDisposed) return;
    error = null;
    try {
      await service.setActionCompleted(task.id, isCompleted);
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> load() async {
    if (_isDisposed) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final listings = await service.loadMainData();
      final tasks = await service.loadActionData();
      if (_isDisposed) return;
      _listings = listings;
      _tasks = tasks;
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void _handleTaskChanges() {
    if (_isDisposed) return;
    _tasks = taskRepository.tasks;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    taskRepository.removeListener(_handleTaskChanges);
    super.dispose();
  }
}
