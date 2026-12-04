import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/data/lapak_seed_data.dart';
import 'package:lapak_warga/screens/main_navigation_screen.dart';
import 'package:lapak_warga/services/lapak_service.dart';
import 'package:lapak_warga/viewmodels/main_navigation_view_model.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('App renders marketplace and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      LapakWargaApp(
        lapakService: LapakService(
          repository: InMemoryLapakRepository(),
          responseDelay: Duration.zero,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Lapak Warga'), findsOneWidget);
    expect(find.text('Belanja dekat, kenal tetangga.'), findsOneWidget);
    expect(find.text('Layanan'), findsOneWidget);

    await tester.tap(find.byTooltip('Notifikasi'));
    await tester.pumpAndSettle();
    expect(find.text('Kerja bakti lingkungan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Layanan'));
    await tester.pumpAndSettle();
    expect(find.text('Layanan warga'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Identitas lapak'), findsOneWidget);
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
        lapakRepository: InMemoryLapakRepository(
          initialItems: [injectedListing],
        ),
        serviceResponseDelay: Duration.zero,
      ),
    );
    await tester.pumpAndSettle();

    final screenContext = tester.element(find.byType(MainNavigationScreen));
    final viewModel = Provider.of<MainNavigationViewModel>(
      screenContext,
      listen: false,
    );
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
}
