import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';

class StorageService {
  StorageService({
    SharedPreferences? sharedPreferences,
    String? baseUrl,
    http.Client? client,
  })  : _sharedPreferences = sharedPreferences,
        _baseUrl = baseUrl,
        _client = client ?? http.Client();

  final SharedPreferences? _sharedPreferences;
  final String? _baseUrl;
  final http.Client _client;
  SharedPreferences? _prefs;

  static const String _tasksKey = 'focusflow_tasks';

  Future<void> init() async {
    _prefs ??= _sharedPreferences ?? await SharedPreferences.getInstance();
  }

  Future<List<Task>> loadTasks() async {
    if (_baseUrl != null && _baseUrl!.isNotEmpty) {
      final response = await _client
          .get(
            Uri.parse(_baseUrl!),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw HttpException('Unable to load tasks', response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is List) {
        return decoded
            .map((taskJson) => Task.fromJson(taskJson as Map<String, dynamic>))
            .toList();
      }

      if (decoded is Map<String, dynamic>) {
        return [Task.fromJson(decoded)];
      }

      throw const FormatException('Unexpected task payload format');
    }

    await init();

    final rawTasks = _prefs!.getStringList(_tasksKey) ?? <String>[];
    return rawTasks
        .map((taskJson) => Task.fromJson(jsonDecode(taskJson) as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    await init();

    final encodedTasks = tasks.map((task) => jsonEncode(task.toJson())).toList();
    await _prefs!.setStringList(_tasksKey, encodedTasks);
  }

  Future<Task> createTask(Task task) async {
    final title = task.title.trim();
    if (title.isEmpty) {
      throw ArgumentError('Task title cannot be empty.');
    }

    if (_baseUrl != null && _baseUrl!.isNotEmpty) {
      final response = await _client
          .post(
            Uri.parse(_baseUrl!),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'title': title, 'completed': false}),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 201) {
        throw HttpException('Unable to create task', response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return Task.fromJson(decoded);
      }

      return Task(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title);
    }

    final createdTask = task.copyWith(id: task.id.isNotEmpty ? task.id : DateTime.now().millisecondsSinceEpoch.toString(), title: title);
    final tasks = await loadTasks();
    tasks.add(createdTask);
    await saveTasks(tasks);
    return createdTask;
  }

  Future<Task> updateTask(String id, {required bool completed, String? title}) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError('Task id cannot be empty.');
    }

    final normalizedTitle = (title ?? '').trim();
    if (_baseUrl != null && _baseUrl!.isNotEmpty) {
      final response = await _client
          .put(
            Uri.parse('$_baseUrl/$normalizedId'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'title': normalizedTitle.isEmpty ? null : normalizedTitle,
              'completed': completed,
            }),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw HttpException('Unable to update task', response.statusCode);
      }

      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return Task.fromJson(decoded);
      }

      return Task(id: normalizedId, title: normalizedTitle.isEmpty ? '' : normalizedTitle, completed: completed);
    }

    final tasks = await loadTasks();
    final index = tasks.indexWhere((task) => task.id == normalizedId);
    if (index == -1) {
      throw ArgumentError('Task with id "$normalizedId" was not found.');
    }

    final updatedTask = tasks[index].copyWith(
      title: normalizedTitle.isEmpty ? tasks[index].title : normalizedTitle,
      completed: completed,
    );
    tasks[index] = updatedTask;
    await saveTasks(tasks);
    return updatedTask;
  }

  Future<void> deleteTask(String id) async {
    final normalizedId = id.trim();
    if (normalizedId.isEmpty) {
      throw ArgumentError('Task id cannot be empty.');
    }

    if (_baseUrl != null && _baseUrl!.isNotEmpty) {
      final response = await _client
          .delete(
            Uri.parse('$_baseUrl/$normalizedId'),
            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 204) {
        throw HttpException('Unable to delete task', response.statusCode);
      }
      return;
    }

    final tasks = await loadTasks();
    final hasTask = tasks.any((task) => task.id == normalizedId);
    if (!hasTask) {
      throw ArgumentError('Task with id "$normalizedId" was not found.');
    }

    final remainingTasks = tasks.where((task) => task.id != normalizedId).toList();
    await saveTasks(remainingTasks);
  }

  Future<void> deleteTasks(List<String> ids) async {
    for (final id in ids) {
      await deleteTask(id);
    }
  }
}

class HttpException implements Exception {
  const HttpException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => '$message (status $statusCode)';
}
