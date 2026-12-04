import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/models/lapak_model.dart';
import 'package:lapak_warga/screens/detail_lapak_screen.dart';
import 'package:lapak_warga/screens/lapak_form_screen.dart';
import 'package:lapak_warga/screens/marketplace_screen.dart';

void main() {
  testWidgets('New listing form reports required fields', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LapakFormScreen()));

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
    await tester.tap(find.text('Lainnya — buat kategori sendiri'));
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
      MaterialApp(home: DetailLapakScreen(item: createdItem!)),
    );
    expect(find.text('Jasa ganti oli'), findsOneWidget);
    expect(find.text('Jasa ganti mesin'), findsOneWidget);
    expect(find.text('Rp 25.000'), findsOneWidget);
    expect(find.text('Rp 150.000'), findsOneWidget);
  });
}
