import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lapak_warga/app/lapak_warga_app.dart';

void main() {
  testWidgets('Home quick actions filter nearby listings', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(LapakWargaApp());

    final serviceAction = find.byKey(const Key('quick-category-services'));
    await tester.ensureVisible(serviceAction);
    await tester.pumpAndSettle();
    await tester.tap(serviceAction);
    await tester.pumpAndSettle();

    final serviceChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Jasa Tukang'),
    );
    expect(serviceChip.selected, isTrue);
    expect(find.text('3 ditemukan'), findsOneWidget);
  });
}
