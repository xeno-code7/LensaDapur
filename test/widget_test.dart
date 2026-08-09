import 'package:flutter_test/flutter_test.dart';
import 'package:lensa_dapur/main.dart';

void main() {
  testWidgets('App initialization smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const LensaDapurApp());
    expect(find.text('Lensa Dapur AI'), findsWidgets);
  });
}
