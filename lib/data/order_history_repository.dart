import 'dart:convert';

import '../domain/models/order_request.dart';
import 'lapak_store.dart';

abstract interface class OrderHistoryRepository {
  Future<List<OrderRequest>> load();

  Future<void> save(List<OrderRequest> orders);
}

class LocalOrderHistoryRepository implements OrderHistoryRepository {
  LocalOrderHistoryRepository({required this.store});

  static const _storageKey = 'order_requests_v1';

  final LapakStore store;

  @override
  Future<List<OrderRequest>> load() async {
    final storedJson = await store.read(_storageKey);
    if (storedJson == null) return const [];

    final Object? decoded = jsonDecode(storedJson);
    if (decoded is! List<Object?>) {
      throw const FormatException('Stored orders must be a JSON list.');
    }
    return List.unmodifiable(
      decoded.map((entry) {
        if (entry is! Map<String, dynamic>) {
          throw const FormatException(
            'Each stored order must be a JSON object.',
          );
        }
        return OrderRequest.fromJson(entry);
      }),
    );
  }

  @override
  Future<void> save(List<OrderRequest> orders) => store.write(
    _storageKey,
    jsonEncode(orders.map((order) => order.toJson()).toList()),
  );
}
