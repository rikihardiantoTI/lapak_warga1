import '../models/lapak_model.dart';
import 'lapak_seed_data.dart';

abstract interface class LapakRepository {
  List<LapakItem> getAll();

  void add(LapakItem item);
}

class InMemoryLapakRepository implements LapakRepository {
  InMemoryLapakRepository({List<LapakItem>? initialItems})
    : _items = List.of(initialItems ?? sampleLapakItems);

  final List<LapakItem> _items;

  @override
  List<LapakItem> getAll() => List.unmodifiable(_items);

  @override
  void add(LapakItem item) {
    _items.insert(0, item);
  }
}
