import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/data/favorite_listings_repository.dart';
import 'package:lapak_warga/di/app_dependencies.dart';
import 'package:lapak_warga/models/lapak_model.dart';
import 'package:lapak_warga/screens/detail_lapak_screen.dart';
import 'package:lapak_warga/screens/lapak_form_screen.dart';
import 'package:lapak_warga/screens/marketplace_screen.dart';

void main() {
  testWidgets('New listing form reports required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LapakFormScreen()));

    expect(find.byKey(const Key('listing-photo-placeholder')), findsOneWidget);
    expect(
      find.text('Unggah foto belum tersedia di versi demo ini.'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Terbitkan lapak'),
      350,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Terbitkan lapak'));
    await tester.pumpAndSettle();

    expect(find.text('Bagian ini wajib diisi.'), findsWidgets);
    expect(find.text('Masukkan nomor telepon yang valid.'), findsOneWidget);
  });

  testWidgets('New listing form fits a narrow phone viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: LapakFormScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('listing-title')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('New listing supports custom categories and multiple prices', (
    WidgetTester tester,
  ) async {
    LapakItem? createdItem;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  createdItem = await Navigator.of(context).push<LapakItem>(
                    MaterialPageRoute(builder: (_) => const LapakFormScreen()),
                  );
                },
                child: const Text('Buka form'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Buka form'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('listing-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Buat kategori sendiri'));
    await tester.pumpAndSettle();

    Future<void> enterField(Key key, String value) async {
      final field = find.byKey(key);
      await tester.scrollUntilVisible(
        field,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(field, value);
      tester.binding.focusManager.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }

    await enterField(const Key('listing-custom-category'), 'Bengkel motor');
    await enterField(const Key('listing-title'), 'Bengkel Budi');
    await enterField(
      const Key('listing-description'),
      'Servis motor warga sekitar.',
    );
    await enterField(const Key('listing-price-name-0'), 'Jasa ganti oli');
    await enterField(const Key('listing-price-value-0'), 'Rp 25.000');

    final addItemButton = find.widgetWithText(
      OutlinedButton,
      'Tambah item / jasa',
    );
    await tester.scrollUntilVisible(
      addItemButton,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(addItemButton);
    await tester.pumpAndSettle();
    await enterField(const Key('listing-price-name-1'), 'Jasa ganti mesin');
    await enterField(const Key('listing-price-value-1'), 'Rp 150.000');
    await enterField(const Key('listing-phone'), '081234567890');
    await enterField(const Key('listing-address'), 'RT 02 / RW 05');

    final publishButton = find.text('Terbitkan lapak');
    await tester.scrollUntilVisible(
      publishButton,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(publishButton);
    await tester.pumpAndSettle();

    expect(createdItem, isNotNull);
    expect(createdItem!.kategori, 'Bengkel motor');
    expect(createdItem!.daftarHarga, hasLength(2));
    expect(createdItem!.daftarHarga.first.nama, 'Jasa ganti oli');
    expect(createdItem!.daftarHarga.last.harga, 'Rp 150.000');
    expect(createdItem!.estimasiHarga, 'Rp 25.000');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MarketplaceScreen(
            items: [createdItem!],
            title: 'Lapak warga',
            onOpenDetail: (_) {},
          ),
        ),
      ),
    );
    final customCategoryChip = find.widgetWithText(ChoiceChip, 'Bengkel motor');
    await tester.ensureVisible(customCategoryChip);
    await tester.tap(customCategoryChip);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(customCategoryChip).selected, isTrue);

    await tester.pumpWidget(
      AppDependencies(
        favoriteListingsRepository: InMemoryFavoriteListingsRepository(),
        child: MaterialApp(home: DetailLapakScreen(item: createdItem!)),
      ),
    );
    expect(find.text('Jasa ganti oli'), findsOneWidget);
    expect(find.text('Jasa ganti mesin'), findsOneWidget);
    expect(find.text('Rp 25.000'), findsOneWidget);
    expect(find.text('Rp 150.000'), findsOneWidget);
  });

  testWidgets('Edit listing form keeps its identity and existing data', (
    WidgetTester tester,
  ) async {
    final original = LapakItem(
      id: 'existing-listing',
      judul: 'Lapak lama',
      pemilik: 'Budi Santoso',
      kategori: 'Jasa Tukang',
      deskripsi: 'Deskripsi lama',
      estimasiHarga: 'Rp 20.000',
      daftarHarga: const [
        LapakPriceItem(nama: 'Servis ringan', harga: 'Rp 20.000'),
      ],
      noHp: '081234567890',
      alamat: 'RT 02 / RW 05',
      latitude: -6.9215,
      longitude: 106.9261,
      jarak: '250 m',
      isBuka: true,
      fotoUrls: const ['image.jpg'],
    );
    LapakItem? updatedItem;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  updatedItem = await Navigator.of(context).push<LapakItem>(
                    MaterialPageRoute(
                      builder: (_) => LapakFormScreen(initialItem: original),
                    ),
                  );
                },
                child: const Text('Edit lapak'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit lapak'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('listing-title')))
          .controller!
          .text,
      'Lapak lama',
    );
    await tester.enterText(
      find.byKey(const Key('listing-title')),
      'Lapak diperbarui',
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

    expect(updatedItem?.id, original.id);
    expect(updatedItem?.judul, 'Lapak diperbarui');
    expect(updatedItem?.fotoUrls, original.fotoUrls);
    expect(updatedItem?.daftarHarga.single.nama, 'Servis ringan');
    expect(updatedItem?.daftarHarga.single.harga, 'Rp 20.000');
  });
}
