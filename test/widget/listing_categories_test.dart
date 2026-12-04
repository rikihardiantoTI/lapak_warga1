import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  testWidgets('Home category card filters its listing grid', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    final serviceShortcut = find.byKey(
      const ValueKey('home-category-Jasa Tukang'),
    );
    await tester.tap(serviceShortcut);
    await tester.pumpAndSettle();

    expect(find.text('Pilihan tetangga'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bengkel Motor Mas Budi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsNothing);
  });

  testWidgets('Home and categories fit a narrow phone viewport', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('navigation-listings')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Category tab filters lapak by marketplace category', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('navigation-listings')));
    await tester.pumpAndSettle();
    expect(find.text('Kategori lapak'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('listing-category-Jasa Tukang')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('listing-category-Jual Beli')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Nasi Uduk & Gorengan Bu Siti'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsOneWidget);
  });
}
