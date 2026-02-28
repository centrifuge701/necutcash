import 'package:flutter_test/flutter_test.dart';
import 'package:necutcash/main.dart';

void main() {
  testWidgets('NecutCash app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const NecutCashApp());
    await tester.pump();
    expect(find.byType(NecutCashApp), findsOneWidget);
  });
}
