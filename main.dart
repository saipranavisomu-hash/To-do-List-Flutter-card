import 'package:flutter/material.dart';

void main() {
  runApp(const TodoApp());
}

// Basic task data model
class Task {
  String title;
  bool isCompleted;

  Task(this.title, {this.isCompleted = false});
}

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'To-Do List',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const TodoHome(),
    );
  }
}

class TodoHome extends StatefulWidget {
  const TodoHome({super.key});

  @override
  State<TodoHome> createState() => _TodoHomeState();
}

class _TodoHomeState extends State<TodoHome> {
  final TextEditingController taskController = TextEditingController();

  List<Task> tasks = [];

  // Add a new task
  void addTask() {
    String taskName = taskController.text.trim();

    if (taskName.isNotEmpty) {
      setState(() {
        tasks.add(Task(taskName));
        taskController.clear();
      });
    }
  }

  // Count remaining tasks
  int get remainingTasks {
    return tasks.where((task) => !task.isCompleted).length;
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My To-Do List'), centerTitle: true),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            // Task input field
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: taskController,
                    decoration: const InputDecoration(
                      hintText: 'Enter a task',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => addTask(),
                  ),
                ),

                const SizedBox(width: 10),

                ElevatedButton(onPressed: addTask, child: const Text('Add')),
              ],
            ),

            const SizedBox(height: 20),

            // Remaining task counter
            Text(
              'Remaining Tasks: $remainingTasks',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // Task list
            Expanded(
              child: tasks.isEmpty
                  ? const Center(child: Text('No tasks yet! Add a task.'))
                  : ListView.builder(
                      itemCount: tasks.length,

                      itemBuilder: (context, index) {
                        Task task = tasks[index];

                        return Dismissible(
                          key: UniqueKey(),
                          direction: DismissDirection.endToStart,

                          onDismissed: (direction) {
                            setState(() {
                              tasks.removeAt(index);
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Task deleted')),
                            );
                          },

                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.all(16),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.white,
                            ),
                          ),

                          child: Card(
                            child: ListTile(
                              leading: Checkbox(
                                value: task.isCompleted,

                                onChanged: (value) {
                                  setState(() {
                                    task.isCompleted = value!;
                                  });
                                },
                              ),

                              title: Text(
                                task.title,
                                style: TextStyle(
                                  decoration: task.isCompleted
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
