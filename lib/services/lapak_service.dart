import '../data/lapak_repository.dart';
import '../models/lapak_model.dart';

class LapakService {
  final LapakRepository repository;
  final Duration responseDelay;

  const LapakService({
    required this.repository,
    this.responseDelay = const Duration(milliseconds: 500),
  });

  Future<List<LapakItem>> loadLapak() async {
    await Future.delayed(responseDelay);
    return repository.getAll();
  }

  Future<List<LapakItem>> addLapak(LapakItem item) async {
    await Future.delayed(responseDelay);
    await repository.add(item);
    return repository.getAll();
  }

  Future<LapakItem?> getLapakById(String id) async {
    await Future.delayed(responseDelay);
    return repository.getById(id);
  }

  Future<List<LapakItem>> updateLapak(LapakItem item) async {
    await Future.delayed(responseDelay);
    await repository.update(item);
    return repository.getAll();
  }

  Future<List<LapakItem>> deleteLapak(String id) async {
    await Future.delayed(responseDelay);
    await repository.delete(id);
    return repository.getAll();
  }
}
