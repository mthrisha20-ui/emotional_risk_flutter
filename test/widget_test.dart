import 'package:flutter_test/flutter_test.dart';
import 'package:emotional_risk_flutter/main.dart';

void main() {
  testWidgets('MindCare AI app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const MindCareApp());

    expect(find.text('MindCare AI'), findsOneWidget);
  });
}