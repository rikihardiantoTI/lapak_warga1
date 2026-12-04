import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/favorite_listings_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/data/repositories/community_info_repository.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';
import 'package:lapak_warga/ui/shell/app_shell.dart';
import 'package:lapak_warga/services/lapak_service.dart';
import 'package:lapak_warga/viewmodels/main_navigation_view_model.dart';
import 'package:provider/provider.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  testWidgets('App renders marketplace and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakService: LapakService(
          repository: InMemoryLapakRepository(),
          responseDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lapak Warga'), findsOneWidget);
    expect(find.text('Belanja dekat, kenal tetangga.'), findsOneWidget);
    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Kerja bakti lingkungan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kategori'));
    await tester.pumpAndSettle();
    expect(find.text('Lapak berdasarkan kategori'), findsOneWidget);
    await tester.tap(find.text('Info Warga'));
    await tester.pumpAndSettle();
    expect(find.text('Informasi Posyandu RW 05'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Status lapak'), findsOneWidget);
  });

  testWidgets('App wires an injected repository into the screen state', (
    WidgetTester tester,
  ) async {
    final injectedListing = sampleLapakItems.first.copyWith(
      id: 'injected-listing',
      judul: 'Lapak dari repository DI',
    );

    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(
          initialItems: [injectedListing],
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    final screenContext = tester.element(find.byType(AppShell));
    final viewModel = Provider.of<MainNavigationViewModel>(
      screenContext,
      listen: false,
    );
    await tester.pumpAndSettle();
    expect(viewModel.items.single.id, 'injected-listing');

    final listingTitle = find.text('Lapak dari repository DI');
    await tester.scrollUntilVisible(
      listingTitle,
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(listingTitle, findsWidgets);
  });

  testWidgets('Search and saved listings are reachable from the home page', (
    WidgetTester tester,
  ) async {
    final firstItem = sampleLapakItems.first;
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(initialItems: [firstItem]),
        favoriteListingsRepository: InMemoryFavoriteListingsRepository(
          initialIds: {firstItem.id},
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Cari lapak'));
    await tester.pumpAndSettle();
    expect(find.text('Cari lapak warga'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Bengkel');
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lapak tersimpan'));
    await tester.pumpAndSettle();
    expect(find.text('Lapak tersimpan'), findsOneWidget);
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.tap(find.text('Bengkel Motor Mas Budi'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Hapus dari favorit'));
    await tester.pumpAndSettle();
    expect(find.text('Lapak dihapus dari favorit.'), findsOneWidget);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada lapak tersimpan'), findsOneWidget);
  });

  testWidgets('Owner can edit and delete a locally stored listing', (
    WidgetTester tester,
  ) async {
    final ownedListing = sampleLapakItems.first.copyWith(id: 'owned-listing');
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(initialItems: [ownedListing]),
        favoriteListingsRepository: InMemoryFavoriteListingsRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lapak saya'));
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit lapak'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('listing-title')),
      'Bengkel Budi Baru',
    );
    tester.binding.focusManager.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final saveButton = find.text('Simpan perubahan');
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Budi Baru'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus lapak'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Anda belum memiliki lapak'), findsOneWidget);
  });

  testWidgets('Residents can post and filter community information', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakStore: InMemoryLapakStore(),
        lapakRepository: InMemoryLapakRepository(),
        communityInfoRepository: InMemoryCommunityInfoRepository(),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Info warga').last);
    await tester.pumpAndSettle();
    expect(find.text('Info warga'), findsWidgets);
    expect(find.text('Kerja bakti lingkungan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah info'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submit-community-info')));
    await tester.pumpAndSettle();
    expect(find.text('Bagian ini wajib diisi.'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(const Key('community-info-title')),
      'Jadwal ronda malam',
    );
    await tester.enterText(
      find.byKey(const Key('community-info-description')),
      'Warga berkumpul di pos ronda pukul 20.00.',
    );
    await tester.enterText(
      find.byKey(const Key('community-info-publisher')),
      'Budi Santoso',
    );
    await tester.tap(find.byKey(const Key('submit-community-info')));
    await tester.pumpAndSettle();

    expect(find.text('Jadwal ronda malam'), findsOneWidget);
    expect(
      find.text('Informasi berhasil disimpan di perangkat ini.'),
      findsOneWidget,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Info RW'));
    await tester.pumpAndSettle();
    expect(find.text('Jadwal ronda malam'), findsOneWidget);
  });
}
