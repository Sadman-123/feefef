import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traveltalk/widgets/tabbed_requirements_widget.dart';

void main() {
  group('TabbedRequirementsWidget Tests', () {
    testWidgets('should display all four tabs', (WidgetTester tester) async {
      Map<String, List<String>> testRequirements = {};
      bool requirementsChanged = false;
      Map<String, List<String>>? lastChangedRequirements;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabbedRequirementsWidget(
              categorizedRequirements: testRequirements,
              onRequirementsChanged: (requirements) {
                requirementsChanged = true;
                lastChangedRequirements = requirements;
              },
            ),
          ),
        ),
      );

      // Verify all four tabs are present
      expect(find.text('Job Holder'), findsOneWidget);
      expect(find.text('Business Person'), findsOneWidget);
      expect(find.text('Student'), findsOneWidget);
      expect(find.text('Other Documents'), findsOneWidget);
    });

    testWidgets('should add requirement when add button is pressed', (WidgetTester tester) async {
      Map<String, List<String>> testRequirements = {};
      bool requirementsChanged = false;
      Map<String, List<String>>? lastChangedRequirements;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabbedRequirementsWidget(
              categorizedRequirements: testRequirements,
              onRequirementsChanged: (requirements) {
                requirementsChanged = true;
                lastChangedRequirements = requirements;
              },
            ),
          ),
        ),
      );

      // Find the text field in the first tab (Job Holder)
      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      // Enter text in the text field
      await tester.enterText(textField, 'Employment certificate');
      await tester.pump();

      // Find and tap the Add button
      final addButton = find.text('Add');
      expect(addButton, findsOneWidget);
      await tester.tap(addButton);
      await tester.pump();

      // Verify that the callback was called
      expect(requirementsChanged, isTrue);
      expect(lastChangedRequirements, isNotNull);
      expect(lastChangedRequirements!['Job Holder'], contains('Employment certificate'));
    });

    testWidgets('should display empty state when no requirements', (WidgetTester tester) async {
      Map<String, List<String>> testRequirements = {};

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabbedRequirementsWidget(
              categorizedRequirements: testRequirements,
              onRequirementsChanged: (requirements) {},
            ),
          ),
        ),
      );

      // Verify empty state message is displayed
      expect(find.text('No job holder requirements added yet'), findsOneWidget);
    });

    testWidgets('should display existing requirements', (WidgetTester tester) async {
      Map<String, List<String>> testRequirements = {
        'Job Holder': ['Employment certificate', 'Salary certificate'],
        'Student': ['Student ID', 'Enrollment certificate'],
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TabbedRequirementsWidget(
              categorizedRequirements: testRequirements,
              onRequirementsChanged: (requirements) {},
            ),
          ),
        ),
      );

      // Switch to Job Holder tab (should be default)
      expect(find.text('Employment certificate'), findsOneWidget);
      expect(find.text('Salary certificate'), findsOneWidget);

      // Switch to Student tab
      await tester.tap(find.text('Student'));
      await tester.pump();

      expect(find.text('Student ID'), findsOneWidget);
      expect(find.text('Enrollment certificate'), findsOneWidget);
    });
  });
}
