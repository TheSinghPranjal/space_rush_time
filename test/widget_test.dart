import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:space_rush_time/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App launches to splash then home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SpaceSurvivalApp());
    expect(find.text('SPACE SURVIVAL'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('SPACE'), findsOneWidget);
    expect(find.text('PLAY'), findsOneWidget);
  });
}
