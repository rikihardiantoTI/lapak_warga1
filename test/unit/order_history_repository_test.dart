import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/order_history_repository.dart';
import 'package:lapak_warga/domain/models/order_request.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  test('order requests persist across repository instances', () async {
    final store = InMemoryLapakStore();
    final repository = LocalOrderHistoryRepository(store: store);
    final request = OrderRequest(
      id: 'order-1',
      listingId: 'listing-1',
      listingTitle: 'Sayur Segar',
      sellerName: 'Siti Aminah',
      buyerName: 'Budi Santoso',
      buyerPhone: '081234567890',
      deliveryAddress: 'Jl. Melati No. 8',
      price: 'Paket kecil — Rp10.000',
      createdAt: DateTime(2026, 12, 6, 10),
    );
    await repository.save([request]);

    final restored = (await LocalOrderHistoryRepository(
      store: store,
    ).load()).single;
    expect(restored.id, request.id);
    expect(restored.listingTitle, request.listingTitle);
    expect(restored.buyerPhone, request.buyerPhone);
    expect(restored.createdAt, request.createdAt);
    expect(restored.status, OrderRequestStatus.waiting);
  });

  test('malformed stored order history is reported', () async {
    final store = InMemoryLapakStore();
    await store.write('order_requests_v1', '{"invalid":true}');
    final repository = LocalOrderHistoryRepository(store: store);

    expect(repository.load(), throwsFormatException);
  });
}
