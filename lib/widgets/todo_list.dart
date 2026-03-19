import 'package:flutter/material.dart';
import 'package:todo/models/todo.dart';
import 'package:todo/widgets/todo_item.dart';

class TodoList extends StatelessWidget {
  final List<Todo> todos;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onDelete;

  const TodoList({
    super.key,
    required this.todos,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: todos.length,
      itemBuilder: (context, index) => TodoItem(
        todo: todos[index],
        onToggle: onToggle,
        onDelete: onDelete,
      ),
    );
  }
}
