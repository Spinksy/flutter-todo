# Architecture & Data Flow

## Data Flow Diagram

```
┌───────────────────────────────────────────────────────────────┐
│                        MyApp                                  │
│                   (StatelessWidget)                           │
│                                                               │
│   MaterialApp                                                 │
│     └── BlocProvider(create: (_) => TodoCubit())             │
│           └── TodoPage                                        │
└───────────────────────────────────────────────────────────────┘
                              │
            BlocProvider makes TodoCubit
            available to the entire subtree
                              │
                              ▼
╔═══════════════════════════════════════════════════════════════╗
║                      TodoCubit                                ║
║                  extends Cubit<TodoState>                      ║
║                                                               ║
║   State: TodoState (sealed)                                   ║
║   Methods: loadTodos(), addTodo(), toggleTodo(), deleteTodo() ║
╚═══════════════════════════════════════════════════════════════╝
       ▲ context.read<TodoCubit>()            │ emit(newState)
       │ (fire-and-forget, no listening)       │ (broadcasts to all listeners)
       │                                       │
       │                                       ▼
┌──────┴────────────────────────────────────────────────────────┐
│                         TodoPage                              │
│                    (StatelessWidget)                           │
│                                                               │
│   BlocBuilder<TodoCubit, TodoState>                           │
│     │                                                         │
│     │  switch (state) {                                       │
│     │                                                         │
│     ├── TodoInitial()  → [ Load Todos Button ]                │
│     ├── TodoLoading()  → [ CircularProgressIndicator ]        │
│     ├── TodoLoaded()   → [ AddTodoField + TodoList ]          │
│     └── TodoError()    → [ Error Message + Retry Button ]     │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

## Example: User taps a checkbox to complete "Build a todo app"

```
┌─────────────┐         ┌──────────────┐         ┌─────────────┐
│  TodoItem    │         │  TodoList     │         │  TodoPage   │
│  (widget)    │         │  (widget)     │         │  (widget)   │
└──────┬──────┘         └──────┬───────┘         └──────┬──────┘
       │                       │                        │
  1. User taps                 │                        │
     Checkbox                  │                        │
       │                       │                        │
  2. onChanged fires           │                        │
     calls onToggle(id)────►  passes callback           │
                              through ──────────►  callback calls
                                                  context.read<TodoCubit>()
                                                        │
                                                        │
                         ╔══════════════════════════════╧═══╗
                         ║           TodoCubit               ║
                         ║                                   ║
                    3.   ║  toggleTodo(id) {                 ║
                         ║    currentState = state;          ║
                         ║    // type-check: is TodoLoaded?  ║
                         ║    // Dart promotes the type ✓    ║
                         ║                                   ║
                    4.   ║    emit(TodoLoaded(updatedList)); ║
                         ║  }                                ║
                         ╚══════════════════╤════════════════╝
                                            │
                                   new TodoState emitted
                                            │
                                            ▼
                         ┌──────────────────────────────────┐
                    5.   │  BlocBuilder detects new state    │
                         │  Re-runs builder function         │
                         │                                   │
                    6.   │  switch hits TodoLoaded(:todos)   │
                         │  Renders updated TodoList         │
                         │  with the toggled item            │
                         └──────────────────────────────────┘
                                            │
                                            ▼
                         ┌──────────────────────────────────┐
                    7.   │  UI updates: checkbox is now      │
                         │  filled, text has strikethrough   │
                         └──────────────────────────────────┘
```

## Example: App startup → Load Todos → Show list

```
TodoCubit created          BlocBuilder reads state         Screen shows
─────────────────          ───────────────────────         ────────────

super(TodoInitial())  ───► switch: TodoInitial()     ───► [Load Todos]
       │                                                    button
       │  user taps button
       │  context.read<TodoCubit>().loadTodos()
       │
       ▼
emit(TodoLoading())   ───► switch: TodoLoading()     ───► [Spinner]
       │
       │  await Future.delayed(2 seconds)
       │  (simulated network request)
       │
       ▼
emit(TodoLoaded([     ───► switch: TodoLoaded(:todos) ──► [AddTodoField]
  Todo(...),                                              [TodoList with
  Todo(...),                                               3 items]
  Todo(...),
]))
```

## Sealed State: Why the compiler has your back

```
sealed class TodoState
     │
     ├── TodoInitial        (no data)
     ├── TodoLoading        (no data)
     ├── TodoLoaded         (has: List<Todo> todos)
     └── TodoError          (has: String message)
```

The `switch` MUST handle all 4. If you add a 5th:

```
     ├── TodoEmpty          (new!)
```

Every `switch` in the codebase becomes a **compile error** until you handle it. No runtime surprises.

## File Responsibilities

```
┌─────────────────────────┐    ┌──────────────────────────────┐
│      DATA LAYER          │    │         UI LAYER              │
│                          │    │                               │
│  models/todo.dart        │    │  widgets/todo_item.dart       │
│  └─ what a todo IS       │    │  └─ how one todo LOOKS        │
│                          │    │                               │
│  cubit/todo_state.dart   │    │  widgets/todo_list.dart       │
│  └─ what states EXIST    │    │  └─ how a list of todos LOOKS │
│                          │    │                               │
│  cubit/todo_cubit.dart   │    │  widgets/add_todo_field.dart  │
│  └─ how state CHANGES    │    │  └─ how text input LOOKS      │
│                          │    │                               │
└─────────────────────────┘    │  main.dart (TodoPage)         │
                                │  └─ CONNECTS data to UI       │
       context.read ◄───────── │     via BlocBuilder            │
       emit() ─────────────► │                               │
                                └──────────────────────────────┘
```

## Core Cycle

**UI event → Cubit method → emit new state → BlocBuilder rebuilds UI**

Data always flows in one direction around this loop, which makes it predictable and easy to debug - you always know where state changes and where the UI reads from.
