import 'package:flutter_test/flutter_test.dart';
import 'package:sahara/main.dart'; // ← change 'myapp' if your project name is different

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const SaharaApp());
    await tester.pumpAndSettle();

    // Verify that the first onboarding text is present
    expect(find.text('Welcome to Sahara'), findsOneWidget);
  });
}
