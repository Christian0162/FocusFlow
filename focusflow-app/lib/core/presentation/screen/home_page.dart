import 'dart:io';

import 'package:flutter/material.dart';

import '../../../config/routes/app_routes.dart';
import '../../../models/task.dart';
import '../../../services/storage_service.dart';
import '../widgets/molecules/progress_card.dart';
import '../widgets/molecules/task_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.storageService});

  final StorageService storageService;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _taskController = TextEditingController();
  List<Task> _tasks = <Task>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    try {
      final tasks = await widget.storageService.loadTasks();

      if (!mounted) {
        return;
      }

      setState(() {
        _tasks = tasks;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
      });
      _showError('Could not load tasks. Please try again.');
    }
  }

  Future<void> _addTask() async {
    final title = _taskController.text.trim();
    if (title.isEmpty) {
      return;
    }

    try {
      final createdTask = await widget.storageService.createTask(
        Task(id: '', title: title),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _tasks.add(createdTask);
        _taskController.clear();
      });
    } catch (error) {
      _showError(_formatError(error));
    }
  }

  Future<void> _toggleTask(Task task) async {
    try {
      final updatedTask = await widget.storageService.updateTask(
        task.id,
        completed: !task.completed,
        title: task.title,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        final index = _tasks.indexWhere((item) => item.id == task.id);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
      });
    } catch (error) {
      _showError(_formatError(error));
    }
  }

  Future<void> _editTask(Task task, String newTitle) async {
    try {
      final updatedTask = await widget.storageService.updateTask(
        task.id,
        completed: task.completed,
        title: newTitle,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        final index = _tasks.indexWhere((item) => item.id == task.id);
        if (index != -1) {
          _tasks[index] = updatedTask;
        }
      });
    } catch (error) {
      _showError(_formatError(error));
    }
  }

  Future<void> _removeTask(Task task) async {
    try {
      await widget.storageService.deleteTask(task.id);

      if (!mounted) {
        return;
      }

      setState(() {
        _tasks.removeWhere((item) => item.id == task.id);
      });
    } catch (error) {
      _showError(_formatError(error));
    }
  }

  Future<void> _clearCompleted() async {
    final completedIds = _tasks.where((task) => task.completed).map((task) => task.id).toList();

    if (completedIds.isEmpty) {
      return;
    }

    try {
      await widget.storageService.deleteTasks(completedIds);

      if (!mounted) {
        return;
      }

      setState(() {
        _tasks.removeWhere((task) => task.completed);
      });
    } catch (error) {
      _showError(_formatError(error));
    }
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatError(Object error) {
    if (error is ArgumentError) {
      return error.message.toString();
    }
    if (error is HttpException) {
      return error.message;
    }
    if (error is SocketException) {
      return 'Could not reach the backend. Make sure the server is running and the URL is correct.';
    }
    if (error is FormatException) {
      return 'The backend returned an unexpected response.';
    }
    return 'Something went wrong. Please try again.';
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final completedCount = _tasks.where((task) => task.completed).length;
    final progressValue = _tasks.isEmpty ? 0.0 : completedCount / _tasks.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'FocusFlow',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Stay calm, stay focused, and finish what matters.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    child: Icon(
                      Icons.auto_awesome,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              ProgressCard(
                completedCount: completedCount,
                totalCount: _tasks.length,
                progressValue: progressValue,
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('task_input_field'),
                      controller: _taskController,
                      decoration: const InputDecoration(
                        hintText: 'Add a task',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                      ),
                      onChanged: (_) {
                        setState(() {});
                      },
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    key: const ValueKey('add_task_button'),
                    onPressed: _taskController.text.trim().isEmpty ? null : () => _addTask(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add task'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Today's tasks",
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _clearCompleted,
                    icon: const Icon(Icons.cleaning_services_outlined),
                    label: const Text('Clear done'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).pushNamed(AppRoutes.insights);
                  },
                  icon: const Icon(Icons.insights_outlined),
                  label: const Text('View insights'),
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: _tasks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 50,
                              color: Colors.grey[500],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'All done — nothing left to tackle.',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        itemCount: _tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = _tasks[index];
                          return TaskCard(
                            task: task,
                            onEdit: (newTitle) => _editTask(task, newTitle),
                            onToggle: () => _toggleTask(task),
                            onDelete: () => _removeTask(task),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
