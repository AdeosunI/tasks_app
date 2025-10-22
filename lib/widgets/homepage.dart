import 'package:flutter/material.dart';
import 'package:tasks_app/data/database_helper.dart';
import 'package:tasks_app/widgets/taskview.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isDarkMode = false;
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _tasks = [];
  late final TextEditingController _newTaskFieldController;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  @override
  void initState() {
    super.initState();
    _newTaskFieldController = TextEditingController();
    _initDatabase();
  }

  Future<void> _initDatabase() async {
    await dbHelper.init();
    final data = await dbHelper.queryAllRows();
    setState(() {
      _tasks = data;
    });
  }

  @override
  void dispose() {
    _newTaskFieldController.dispose();
    super.dispose();
  }

  Future<void> addTask(String name) async {
    final String newTaskName = name.trim();
    if (newTaskName.isEmpty) return;

    await dbHelper.insert({'name': newTaskName});

    final data = await dbHelper.queryAllRows();
    setState(() {
      _tasks = data;
    });

    _newTaskFieldController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final addTaskRow = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 300,
          child: TextField(
            onEditingComplete: () {
              addTask(_newTaskFieldController.text);
              FocusScope.of(
                context,
              ).requestFocus(FocusScope.of(context).focusedChild);
            },
            controller: _newTaskFieldController,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: 'task name',
              labelText: 'Create a new task',
            ),
          ),
        ),
        IconButton(
          onPressed: () => addTask(_newTaskFieldController.text),
          icon: const Icon(Icons.add),
          tooltip: 'Add Task',
        ),
      ],
    );

    final tasks = _tasks.isEmpty
        ? const Center(
            child: Text('Create tasks below for them to be displayed here'),
          )
        : ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: _tasks.length,
            itemBuilder: (_, index) {
              final task = _tasks[index];

              return SizedBox(
                key: ValueKey(task['id']),
                height: 65,
                child: Taskview(
                  task: task,
                  toggleDone: () async {
                    final newStatus = task['is_complete'] == 0;
                    await dbHelper.updateIsComplete(task['id'], newStatus);
                    final data = await dbHelper.queryAllRows();
                    setState(() {
                      _tasks = data;
                    });
                  },
                  deleteTask: () async {
                    await dbHelper.delete(task['id']);
                    final data = await dbHelper.queryAllRows();
                    setState(() {
                      _tasks = data;
                    });
                  },
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 20),
          );

    return Theme(
      data: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tasks'),
          actions: [
            IconButton(
              icon: Icon(_isDarkMode ? Icons.wb_sunny : Icons.nightlight_round),
              onPressed: _toggleTheme,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              spacing: 30,
              children: [
                Expanded(child: Scrollbar(child: tasks)),
                addTaskRow,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
