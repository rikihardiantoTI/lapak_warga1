import 'package:lapak_warga/data/lapak_store.dart';

class InMemoryLapakStore implements LapakStore {
  final Map<String, String> _values = {};

  @override
  Future<String?> read(String key) async => _values[key];

  @override
  Future<void> write(String key, String value) async {
    _values[key] = value;
  }
}
