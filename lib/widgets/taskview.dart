import 'package:flutter/material.dart';

class Taskview extends StatelessWidget {
  final VoidCallback toggleDone;
  final VoidCallback deleteTask;
  final Map<String, dynamic> task;

  const Taskview({
    super.key,
    required this.toggleDone,
    required this.deleteTask,
    required this.task,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Checkbox(
                value: (task['is_complete'] == 1 ? true : false),
                onChanged: (_) => toggleDone(),
              ),
              const SizedBox(width: 8),
              Text(
                task['name'],
                style: const TextStyle(fontSize: 16),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: deleteTask,
          ),
        ],
      ),
    );
  }
}
