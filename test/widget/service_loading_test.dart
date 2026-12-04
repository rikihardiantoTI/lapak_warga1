import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';
import 'package:lapak_warga/models/lapak_model.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  testWidgets('Shows loading state while the service is waiting', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: const Duration(milliseconds: 100),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsWidgets);

    await tester.pumpAndSettle();
    expect(find.text('Belanja dekat, kenal tetangga.'), findsOneWidget);
  });

  testWidgets('Shows an error and retry action when loading fails', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: _FailingLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Beranda gagal dimuat'), findsOneWidget);
    expect(find.textContaining('Data source unavailable'), findsOneWidget);
    expect(find.text('Coba lagi'), findsOneWidget);
  });
}

class _FailingLapakRepository implements LapakRepository {
  @override
  Future<List<LapakItem>> getAll() async =>
      throw Exception('Data source unavailable');

  @override
  Future<LapakItem?> getById(String id) async =>
      throw Exception('Data source unavailable');

  @override
  Future<void> add(LapakItem item) async =>
      throw Exception('Data source unavailable');

  @override
  Future<void> update(LapakItem item) async =>
      throw Exception('Data source unavailable');

  @override
  Future<void> delete(String id) async =>
      throw Exception('Data source unavailable');
}
