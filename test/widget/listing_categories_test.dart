import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';
import 'package:lapak_warga/data/repositories/lapak_repository.dart';

import '../support/in_memory_lapak_store.dart';

void main() {
  testWidgets('Category tab filters listings for each segment', (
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

    await tester.tap(find.text('Kategori'));
    await tester.pumpAndSettle();
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsOneWidget);

    await tester.tap(find.text('Jasa Tukang'));
    await tester.pumpAndSettle();
    expect(find.text('Bengkel Motor Mas Budi'), findsOneWidget);
    expect(find.text('Nasi Uduk & Gorengan Bu Siti'), findsNothing);

    await tester.tap(find.text('Info Warga'));
    await tester.pumpAndSettle();
    expect(find.text('Informasi Posyandu RW 05'), findsOneWidget);
  });
}
