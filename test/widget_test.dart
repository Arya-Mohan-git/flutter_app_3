import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_demo2/main.dart';

void main() {
  testWidgets('Adds, toggles, clears, and deletes tasks', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SimpleTasksApp());

    expect(find.text('No tasks yet'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Buy milk');
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('No tasks yet'), findsNothing);
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('1 remaining · 0 done'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Walk dog');
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('2 remaining · 0 done'), findsOneWidget);

    await tester.tap(find.text('Buy milk'));
    await tester.pump();

    expect(find.text('1 remaining · 1 done'), findsOneWidget);
    expect(find.text('Clear done'), findsOneWidget);

    await tester.tap(find.text('Clear done'));
    await tester.pump();

    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Walk dog'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(find.text('Walk dog'), findsNothing);
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets('Ignores blank task submissions', (WidgetTester tester) async {
    await tester.pumpWidget(const SimpleTasksApp());

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Add'));
    await tester.pump();

    expect(find.text('No tasks yet'), findsOneWidget);
  });
}
