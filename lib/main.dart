import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:todo/cubit/todo_cubit.dart';
import 'package:todo/models/todo.dart';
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
      body: Column(
        children: [
          AddTodoField(
            onSubmit: (title) => context.read<TodoCubit>().addTodo(title),
          ),
          Expanded(
            child: BlocBuilder<TodoCubit, List<Todo>>(
              builder: (context, todos) {
                return TodoList(
                  todos: todos,
                  onToggle: (id) => context.read<TodoCubit>().toggleTodo(id),
                  onDelete: (id) => context.read<TodoCubit>().deleteTodo(id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
