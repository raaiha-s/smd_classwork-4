import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class TodoItem {
  String title;
  bool isDone;

  TodoItem({required this.title, this.isDone = false});

  Map<String, dynamic> toJson() => {'title': title, 'isDone': isDone};

  factory TodoItem.fromJson(Map<String, dynamic> json) =>
      TodoItem(title: json['title'], isDone: json['isDone']);
}

Future<void> saveTodos(List<TodoItem> todos) async {
  final prefs = await SharedPreferences.getInstance();
  final encoded = jsonEncode(todos.map((e) => e.toJson()).toList());
  await prefs.setString('todos', encoded);
}

Future<List<TodoItem>> loadTodos() async {
  final prefs = await SharedPreferences.getInstance();
  final String? todosJson = prefs.getString('todos');
  if (todosJson == null) return [];
  final List<dynamic> decoded = jsonDecode(todosJson);
  return decoded.map((e) => TodoItem.fromJson(e)).toList();
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  // Test 1: Saving and loading todos persists correctly
  test('saveTodos and loadTodos should persist todo items', () async {
    final todos = [
      TodoItem(title: 'Buy groceries', isDone: false),
      TodoItem(title: 'Walk the dog', isDone: true),
    ];

    await saveTodos(todos);
    final loaded = await loadTodos();

    expect(loaded.length, 2);
    expect(loaded[0].title, 'Buy groceries');
    expect(loaded[0].isDone, false);
    expect(loaded[1].title, 'Walk the dog');
    expect(loaded[1].isDone, true);
  });

  // Test 2: Toggling a todo's isDone state saves correctly
  test('toggling isDone state should be persisted', () async {
    final todos = [TodoItem(title: 'Read a book', isDone: false)];

    await saveTodos(todos);

    // Simulate toggling
    final loaded = await loadTodos();
    loaded[0].isDone = true;
    await saveTodos(loaded);

    final reloaded = await loadTodos();
    expect(reloaded[0].isDone, true);
  });

  // Test 3: Deleting a todo removes it from storage
  test('deleting a todo should remove it from saved list', () async {
    final todos = [
      TodoItem(title: 'Task A'),
      TodoItem(title: 'Task B'),
    ];

    await saveTodos(todos);

    final loaded = await loadTodos();
    loaded.removeWhere((t) => t.title == 'Task A');
    await saveTodos(loaded);

    final reloaded = await loadTodos();
    expect(reloaded.length, 1);
    expect(reloaded[0].title, 'Task B');
  });
}