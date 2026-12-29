
import 'package:flutter_test/flutter_test.dart';
import 'package:bonita/main.dart';

void main() {
  testWidgets(
    'Bonita opens and navigates to Designer',
        (WidgetTester tester) async {

      // Start the application.
      await tester.pumpWidget(const MyApp());

      // Verify the welcome page.
      expect(
        find.text('Design your bracelet'),
        findsOneWidget,
      );

      // Verify the Start Designing button.
      expect(
        find.text('Start Designing'),
        findsOneWidget,
      );

      // Tap Start Designing.
      await tester.tap(
        find.text('Start Designing'),
      );

      // Wait for navigation to finish.
      await tester.pumpAndSettle();

      // Verify DesignerPage is displayed.
      expect(
        find.text('Bonita Designer'),
        findsOneWidget,
      );
    },
  );
}
