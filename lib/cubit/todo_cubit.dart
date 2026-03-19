import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/cubit/todo_state.dart';
import 'package:todo/models/todo.dart';

class TodoCubit extends Cubit<TodoState> {
  TodoCubit() : super(const TodoInitial());

  Future<void> loadTodos() async {
    emit(const TodoLoading());

    // Simulate a network request
    await Future.delayed(const Duration(seconds: 2));

    emit(const TodoLoaded([
      Todo(id: '1', title: 'Learn Flutter widgets', isCompleted: true),
      Todo(id: '2', title: 'Build a todo app'),
      Todo(id: '3', title: 'Understand state management'),
    ]));
  }

  void addTodo(String title) {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    final newTodo = Todo(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
    emit(TodoLoaded([...currentState.todos, newTodo]));
  }

  void toggleTodo(String id) {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    emit(TodoLoaded([
      for (final todo in currentState.todos)
        if (todo.id == id)
          todo.copyWith(isCompleted: !todo.isCompleted)
        else
          todo,
    ]));
  }

  void deleteTodo(String id) {
    final currentState = state;
    if (currentState is! TodoLoaded) return;

    emit(TodoLoaded(
      currentState.todos.where((todo) => todo.id != id).toList(),
    ));
  }
}
