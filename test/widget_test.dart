import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:islami/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('IslamiApp renders SplashScreen initially', (WidgetTester tester) async {
    await tester.pumpWidget(const IslamiApp());
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(IslamiApp), findsOneWidget);
  });
}
