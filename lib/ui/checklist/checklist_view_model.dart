import 'package:flutter/foundation.dart';

import '../../data/repositories/community_task_repository.dart';
import '../../data/services/lapak_warga_service.dart';
import '../../domain/models/community_task.dart';

class ChecklistViewModel extends ChangeNotifier {
  ChecklistViewModel({required this.service, required this.repository}) {
    repository.addListener(_handleRepositoryChanges);
  }

  final LapakWargaService service;
  final CommunityTaskRepository repository;
  bool isLoading = true;
  Object? error;
  bool _isDisposed = false;

  List<CommunityTask> get pendingTasks =>
      repository.tasks.where((task) => !task.isCompleted).toList();
  List<CommunityTask> get completedTasks =>
      repository.tasks.where((task) => task.isCompleted).toList();
  int get incompleteCount => repository.incompleteCount;

  Future<void> load() async {
    if (_isDisposed) return;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await service.loadActionData();
      if (!_isDisposed) error = repository.error;
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  Future<void> setCompleted(CommunityTask task, bool completed) async {
    if (_isDisposed) return;
    error = null;
    try {
      await service.setActionCompleted(task.id, completed);
    } on Exception catch (exception) {
      if (!_isDisposed) error = exception;
    } finally {
      if (!_isDisposed) notifyListeners();
    }
  }

  void _handleRepositoryChanges() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    repository.removeListener(_handleRepositoryChanges);
    super.dispose();
  }
}
