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
}
