import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:todo/main.dart';

void main() {
  /// Helper: starts the app, taps "Load Todos", and waits for the
  /// simulated 2-second network delay to complete.
  Future<void> pumpAndLoad(WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // We start in TodoInitial - tap the load button
    await tester.tap(find.text('Load Todos'));

    // Advance past the 2-second simulated delay and rebuild
    await tester.pumpAndSettle(const Duration(seconds: 2));
  }

  testWidgets('Shows Load Todos button initially', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Load Todos'), findsOneWidget);
    expect(find.text('Learn Flutter widgets'), findsNothing);
  });

  testWidgets('Shows loading spinner then todo list', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Load Todos'));
    await tester.pump(); // one frame - now in TodoLoading

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    // Let the Future.delayed complete
    await tester.pumpAndSettle(const Duration(seconds: 2));

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Learn Flutter widgets'), findsOneWidget);
    expect(find.text('Build a todo app'), findsOneWidget);
    expect(find.text('Understand state management'), findsOneWidget);
  });

  testWidgets('Can add a new todo', (WidgetTester tester) async {
    await pumpAndLoad(tester);

    await tester.enterText(find.byType(TextField), 'Buy groceries');
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('Buy groceries'), findsOneWidget);
  });

  testWidgets('Can toggle a todo', (WidgetTester tester) async {
    await pumpAndLoad(tester);

    // "Build a todo app" starts uncompleted - tap its checkbox
    final checkboxes = find.byType(Checkbox);
    await tester.tap(checkboxes.at(1));
    await tester.pump();

    // Verify it's now checked
    final checkbox = tester.widget<Checkbox>(checkboxes.at(1));
    expect(checkbox.value, isTrue);
  });

  testWidgets('Can delete a todo', (WidgetTester tester) async {
    await pumpAndLoad(tester);

    expect(find.text('Build a todo app'), findsOneWidget);

    // Tap the delete button on the second item
    final deleteButtons = find.byIcon(Icons.delete_outline);
    await tester.tap(deleteButtons.at(1));
    await tester.pump();

    expect(find.text('Build a todo app'), findsNothing);
  });
}
