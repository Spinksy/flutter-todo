import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/cubit/todo_cubit.dart';
import 'package:todo/cubit/todo_state.dart';
import 'package:todo/widgets/add_todo_field.dart';
import 'package:todo/widgets/todo_list.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Todo App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: BlocProvider(
        create: (_) => TodoCubit(),
        child: const TodoPage(),
      ),
    );
  }
}

class TodoPage extends StatelessWidget {
  const TodoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('My Todos'),
      ),
      body: BlocBuilder<TodoCubit, TodoState>(
        builder: (context, state) {
          return switch (state) {
            TodoInitial() => Center(
                child: ElevatedButton(
                  onPressed: () => context.read<TodoCubit>().loadTodos(),
                  child: const Text('Load Todos'),
                ),
              ),
            TodoLoading() => const Center(
                child: CircularProgressIndicator(),
              ),
            TodoLoaded(:final todos) => Column(
                children: [
                  AddTodoField(
                    onSubmit: (title) =>
                        context.read<TodoCubit>().addTodo(title),
                  ),
                  Expanded(
                    child: TodoList(
                      todos: todos,
                      onToggle: (id) =>
                          context.read<TodoCubit>().toggleTodo(id),
                      onDelete: (id) =>
                          context.read<TodoCubit>().deleteTodo(id),
                    ),
                  ),
                ],
              ),
            TodoError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Error: $message'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.read<TodoCubit>().loadTodos(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
          };
        },
      ),
    );
  }
}
