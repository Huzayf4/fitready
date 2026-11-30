import 'package:flutter_test/flutter_test.dart';
import 'package:fitready/main.dart';

void main() {
  testWidgets('FitReady loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const FitReadyApp());

    expect(find.text('FitReady'), findsOneWidget);
    expect(find.text('Body Profile'), findsOneWidget);
    expect(find.text('CALCULATE DAILY CALORIES'), findsOneWidget);
  });
}
