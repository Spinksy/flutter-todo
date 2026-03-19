import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/models/todo.dart';

class TodoCubit extends Cubit<List<Todo>> {
  TodoCubit()
      : super([
          const Todo(id: '1', title: 'Learn Flutter widgets', isCompleted: true),
          const Todo(id: '2', title: 'Build a todo app'),
          const Todo(id: '3', title: 'Understand state management'),
        ]);

  void addTodo(String title) {
    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
    emit([...state, newTodo]);
  }

  void toggleTodo(String id) {
    emit([
      for (final todo in state)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ]);
  }

  void deleteTodo(String id) {
    emit(state.where((todo) => todo.id != id).toList());
  }
}
