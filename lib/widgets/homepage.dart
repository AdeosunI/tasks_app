import 'package:flutter/material.dart';
import 'package:tasks_app/data/tasks.dart';
import 'package:tasks_app/widgets/taskview.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isDarkMode = false;

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  final List<Task> _tasks = [
    Task(name: 'wash dishes'),
    Task(name: 'do homework', isComplete: true),
    Task(name: 'buy food'),
  ];
  late final TextEditingController _newTaskFieldController;

  @override
  void initState() {
    _newTaskFieldController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _newTaskFieldController.dispose();
    super.dispose();
  }

  void addTask(String name) {
    final String newTaskName = name.trim();

    if (newTaskName.isEmpty) return;

    Task newTask = Task(name: newTaskName);

    setState(() {
      _tasks.add(newTask);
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
            decoration: InputDecoration(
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
        ? Center(
            child: Text('Create tasks below for them to be displayed here'),
          )
        : ListView.separated(
            padding: const EdgeInsets.all(8),
            itemCount: _tasks.length,
            itemBuilder: (_, index) => SizedBox(
              key: ValueKey(_tasks[index].hashCode),
              height: 65,
              child: Taskview(
                task: _tasks[index],
                toggleDone: () {
                  setState(() {
                    _tasks[index].isComplete = !(_tasks[index].isComplete);
                  });
                },
                deleteTask: () {
                  setState(() {
                    _tasks.removeAt(index);
                  });
                },
              ),
            ),
            separatorBuilder: (_, _) => SizedBox(height: 20),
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
