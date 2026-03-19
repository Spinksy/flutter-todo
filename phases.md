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