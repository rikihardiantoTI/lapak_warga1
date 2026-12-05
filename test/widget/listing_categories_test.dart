import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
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
    expect(tester.takeException(), isNull);

    final serviceShortcut = find.byKey(
      const ValueKey('home-category-Jasa Tukang'),
    );
    await tester.ensureVisible(serviceShortcut);
    await tester.pumpAndSettle();
    await tester.tap(serviceShortcut);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Pilihan tetangga'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Pilihan tetangga'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Bengkel Motor Mas Budi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsNothing);
  });

  testWidgets('Home create-lapak card opens the listing form', (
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

    final createListingCard = find.byKey(
      const ValueKey('home-category-create-listing'),
    );
    await tester.ensureVisible(createListingCard);
    await tester.pumpAndSettle();
    await tester.tap(createListingCard);
    await tester.pumpAndSettle();

    expect(find.text('Buat lapak baru'), findsOneWidget);
    expect(find.text('Identitas lapak'), findsOneWidget);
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

  testWidgets('Lapak search and open filter work together', (
    WidgetTester tester,
  ) async {
    final closedListing = sampleLapakItems.first.copyWith(
      id: 'closed-bengkel',
      judul: 'Bengkel Khusus Tutup',
      isBuka: false,
    );
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(
          initialItems: [sampleLapakItems.first, closedListing],
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('navigation-listings')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('listing-search-field')),
      'bengkel',
    );
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Bengkel Khusus Tutup'), findsOneWidget);

    await tester.tap(find.byKey(const Key('listing-open-only-filter')));
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Bengkel Khusus Tutup'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('listing-search-field')),
      'tidak ada lapak ini',
    );
    await tester.pumpAndSettle();
    expect(find.text('Lapak tidak ditemukan'), findsOneWidget);
    await tester.tap(find.byKey(const Key('listing-clear-filters')));
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Bengkel Khusus Tutup'), findsOneWidget);
  });
}
