## Phase 1 Complete - StatelessWidget

  Here's what we built and the concepts to understand:

  #### What's in the app now:

  - lib/models/todo.dart - A simple Todo data class. It's immutable (all fields are final) and uses a const constructor. This is just plain Dart - no Flutter magic.
  - lib/widgets/todo_item.dart - A StatelessWidget that takes a Todo and renders it as a ListTile. Notice how build() is a pure function: same todo in, same widget tree out, every time.
  - lib/widgets/todo_list.dart - Another StatelessWidget that takes a list of todos and renders them with ListView.builder. It delegates rendering each item to TodoItem.
  - lib/main.dart - MyApp (StatelessWidget) sets up MaterialApp with a theme. TodoPage (also StatelessWidget) creates a hardcoded list of todos and passes them to TodoList.

  #### Key concept: UI = f(data)
  Every widget here is a pure function of its inputs. TodoPage.build() always produces the same 3 items. TodoItem.build() always renders the same ListTile for a given Todo. There's no internal state anywhere.

  The limitation you should feel: Try tapping on a todo - nothing happens. You can't add, complete, or delete items. The list is frozen because there's no mutable state. That's what Phase 2 will solve.

  ## Phase 2 Complete - StatefulWidget

  Here's what changed and the concepts to understand:

  #### What's new

  lib/models/todo.dart - Added copyWith(). Since Todo is immutable (all fields final), we can't do todo.isCompleted = true. Instead, copyWith creates a new Todo with one field changed. This is a core Dart pattern you'll use everywhere.

  lib/widgets/add_todo_field.dart - A new StatefulWidget, but notice it only manages local UI state (the text in the text field via TextEditingController). It doesn't know anything about the todo list. When the user submits, it just calls the onSubmit callback and clears itself.
  Also note dispose() - the State lifecycle requires you to clean up controllers when the widget is removed from the tree.

  lib/widgets/todo_item.dart - Still a StatelessWidget, but now accepts onToggle and onDelete callbacks. It replaced the static Icon with a real Checkbox widget and added a delete IconButton. The item doesn't do anything itself - it just tells its parent "hey, the user tapped
  toggle/delete on this id."

  lib/widgets/todo_list.dart - Still stateless, just passes the callbacks through to each TodoItem.

  lib/main.dart - The big change. TodoPage is now a StatefulWidget with _TodoPageState. The state holds _todos as a mutable list and has three methods:
  - _addTodo - creates a new Todo and adds it to the list
  - _toggleTodo - finds a todo by id and uses copyWith to flip isCompleted
  - _deleteTodo - removes a todo by id

  Each method wraps its changes in setState(() { ... }), which tells Flutter "something changed, please re-run build()."

  #### Key concept: The callback pattern

  Data flows down (parent passes todos list to TodoList to TodoItem). Events flow up (user taps checkbox → TodoItem calls onToggle → TodoList forwards it → _TodoPageState handles it). This is how Flutter decouples widgets.

  #### The limitation you should feel

  All the state logic (_addTodo, _toggleTodo, _deleteTodo) lives inside _TodoPageState. This widget is now responsible for both how the UI looks and how the data behaves. If you added a second screen that needed access to the same todo list, you'd be stuck. That's what Phase 3
  (Cubit) will solve.

  ## Phase 3 Complete - Cubit

  The app behaves identically to Phase 2, but the architecture is fundamentally different. Here's what changed:

  New file: lib/cubit/todo_cubit.dart

  This is where the _addTodo, _toggleTodo, and _deleteTodo logic moved to. Compare it side-by-side with _TodoPageState from Phase 2:
  
  ┌──────────────────────────────────────────┬───────────────────────────────────────┐
  │         Phase 2 (_TodoPageState)         │          Phase 3 (TodoCubit)          │
  ├──────────────────────────────────────────┼───────────────────────────────────────┤
  │ setState(() { _todos.add(...) })         │ emit([...state, newTodo])             │
  ├──────────────────────────────────────────┼───────────────────────────────────────┤
  │ setState(() { _todos[i] = ... })         │ emit([for (final todo in state) ...]) │
  ├──────────────────────────────────────────┼───────────────────────────────────────┤
  │ setState(() { _todos.removeWhere(...) }) │ emit(state.where(...).toList())       │
  └──────────────────────────────────────────┴───────────────────────────────────────┘
  
  The logic is the same - it just lives in a different place. emit() replaces setState(). Instead of mutating a list in place, we always create a new list (the [...state, newTodo] spread syntax). This is immutable state management.

  Changed file: lib/main.dart

  #### Three important things happened:

  1. TodoPage is back to a StatelessWidget. It no longer owns any mutable state. Compare this to Phase 2 where it was a StatefulWidget with 30+ lines of state logic. Now it's a clean, simple widget.
  2. BlocProvider wraps TodoPage and creates the TodoCubit. This makes the cubit available to any widget in the subtree. Think of it as "here's where the state lives" in the widget tree.
  3. BlocBuilder<TodoCubit, List<Todo>> rebuilds its child whenever the cubit emits new state. This replaces the implicit rebuild that setState triggered.
  4. context.read<TodoCubit>() grabs the cubit to call methods on it. It does not listen for changes - it just gets the reference. This is used for the onSubmit, onToggle, and onDelete callbacks.

  #### What didn't change

  TodoItem, TodoList, and AddTodoField are completely untouched. They don't know or care that state management moved from setState to a Cubit. They still just receive data and fire callbacks. This is good separation of concerns.

  #### The limitation you should feel

  TodoCubit extends Cubit<List<Todo>> - its state type is a raw List<Todo>. What if we needed to show a loading spinner while fetching todos from a server? Or an error message if the fetch fails? We'd have to add boolean flags like isLoading and nullable fields like errorMessage,
   and check them in the right order. That's fragile and error-prone. Phase 4 solves this with typed states.