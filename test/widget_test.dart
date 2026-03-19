import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/main.dart';

void main() {
  testWidgets('Todo list displays items', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('My Todos'), findsOneWidget);
    expect(find.text('Learn Flutter widgets'), findsOneWidget);
    expect(find.text('Build a todo app'), findsOneWidget);
    expect(find.text('Understand state management'), findsOneWidget);
  });

  testWidgets('Can add a new todo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(find.byType(TextField), 'Buy groceries');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Buy groceries'), findsOneWidget);
  });

  testWidgets('Can toggle a todo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // "Build a todo app" starts uncompleted - tap its checkbox
    final checkboxes = find.byType(Checkbox);
    await tester.tap(checkboxes.at(1));
    await tester.pump();

    // Verify it's now checked
    final checkbox = tester.widget<Checkbox>(checkboxes.at(1));
    expect(checkbox.value, isTrue);
  });

  testWidgets('Can delete a todo', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Build a todo app'), findsOneWidget);

    // Tap the delete button on the second item
    final deleteButtons = find.byIcon(Icons.delete_outline);
    await tester.tap(deleteButtons.at(1));
    await tester.pump();

    expect(find.text('Build a todo app'), findsNothing);
  });
}
