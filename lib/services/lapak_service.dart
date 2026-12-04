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
    repository.add(item);
    return repository.getAll();
  }
}
