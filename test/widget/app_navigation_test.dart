import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/lapak_repository.dart';
import 'package:lapak_warga/services/lapak_service.dart';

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
}
