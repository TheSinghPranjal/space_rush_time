import 'package:flutter_test/flutter_test.dart';
import 'package:space_rush_time/main.dart';

void main() {
  testWidgets('App launches', (WidgetTester tester) async {
    await tester.pumpWidget(const SpaceSurvivalApp());
    expect(find.text('SPACE'), findsOneWidget);
  });
}
