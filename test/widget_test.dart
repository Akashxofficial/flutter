import 'package:flutter_test/flutter_test.dart';
import 'package:tanios_ai/main.dart';

void main() {
  testWidgets('TaniOS App Smoke Test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const TaniOSApp());

    // Basic assertion to ensure it boots without throwing
    expect(find.byType(TaniOSApp), findsOneWidget);
  });
}
