import 'package:flutter/material.dart';
import 'package:lista_de_tarefas/models/todo.dart';
import 'package:lista_de_tarefas/pages/widgets/todo_list_item.dart';
import 'package:lista_de_tarefas/repositories/todo_repository.dart';

class TodoListPage extends StatefulWidget {
  const TodoListPage({Key? key}) : super(key: key);

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
  final TextEditingController todoController = TextEditingController();
  List<Todo> todos = [];
  Todo? editingTodo;
  final TodoRepository todoRepository = TodoRepository();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    todoRepository.getTodoList().then((value) {
      setState(() {
        todos = value;
      });
    });
  }

  void onAddOrEditTodo() {
    String text = todoController.text;
    if (text.isEmpty) return;

    setState(() {
      if (editingTodo != null) {
        final index = todos.indexOf(editingTodo!);
        if (index != -1) {
          todos[index].title = text;
        }
        editingTodo = null;
      } else {
        Todo newTodo = Todo(title: text, dateTime: DateTime.now());
        todos.add(newTodo);
      }
    });

    todoController.clear();
    todoRepository.saveTodoList(todos);
  }

  void onStartEditing(Todo todo) {
    setState(() {
      editingTodo = todo;
      todoController.text = todo.title;
    });
  }

  void onDeleteTodo(Todo todo) {
    final int todoIndex = todos.indexOf(todo);
    final Todo deletedTodo = todo;

    setState(() {
      todos.remove(todo);
    });
    todoRepository.saveTodoList(todos);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Tarefa "${deletedTodo.title}" removida.',
          style: const TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Desfazer',
          textColor: const Color(0xff2D7240),
          onPressed: () {
            setState(() {
              todos.insert(todoIndex, deletedTodo);
            });
            todoRepository.saveTodoList(todos);
          },
        ),
      ),
    );
  }

  void showConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Limpar todas as tarefas?'),
          content: const Text('Tem certeza que deseja limpar tudo?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(foregroundColor: Color(0xff2D7240)),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  todos.clear();
                });
                todoRepository.saveTodoList(todos);
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Limpar tudo'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: todoController,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          labelText: 'Adicione ou Edite uma Tarefa',
                          labelStyle: const TextStyle(
                            color: Color(0xff2D7240),),
                          hintText: 'Ex: Estudar Flutter',
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: Color(0xff2D7240),
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ),

                    SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onAddOrEditTodo,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff2D7240),
                        padding: const EdgeInsets.all(14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: Icon(
                        editingTodo != null ? Icons.done : Icons.add,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: todos.length,
                    itemBuilder: (context, index) {
                      return TodoListItem(
                        todo: todos[index],
                        onDelete: onDeleteTodo,
                        onEdit: onStartEditing,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Você possui ${todos.length} tarefas pendentes',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: showConfirmationDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xff2D7240),
                        padding: const EdgeInsets.all(14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      child: const Text(
                        'Limpar tudo',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
