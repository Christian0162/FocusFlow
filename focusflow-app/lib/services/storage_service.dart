// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/constants/app_constants.dart';
import '../models/task.dart';

class StorageService {
  StorageService({
    SharedPreferences? sharedPreferences,
    String? baseUrl,
    Dio? dio,
  })  : _sharedPreferences = sharedPreferences,
        _baseUrl = baseUrl,
        _dio = dio;

  final SharedPreferences? _sharedPreferences;
  final String? _baseUrl;
  final Dio? _dio;
  SharedPreferences? _prefs;

  static const String _tasksKey = AppConstants.tasksKey;

  Future<void> init() async {
    _prefs ??= _sharedPreferences ?? await SharedPreferences.getInstance();
  }

  Future<List<Task>> loadTasks() async {
    if (_baseUrl != null && _baseUrl.isNotEmpty && _dio != null) {
      try {
        final response = await _dio.get('');

        final decoded = response.data;
        if (decoded is List) {
          return decoded
              .map((taskJson) => Task.fromJson(taskJson as Map<String, dynamic>))
              .toList();
        }

        if (decoded is Map<String, dynamic>) {
          return [Task.fromJson(decoded)];
        }

        throw const FormatException('Unexpected task payload format');
      } on DioException catch (e) {
        throw _handleDioError(e, 'Unable to load tasks');
      }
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

    if (_baseUrl != null && _baseUrl.isNotEmpty && _dio != null) {
      try {
        final response = await _dio.post(
          '',
          data: {'title': title, 'completed': false},
        );

        final decoded = response.data;
        if (decoded is Map<String, dynamic>) {
          return Task.fromJson(decoded);
        }

        return Task(id: DateTime.now().millisecondsSinceEpoch.toString(), title: title);
      } on DioException catch (e) {
        throw _handleDioError(e, 'Unable to create task');
      }
    }

    final createdTask = task.copyWith(
      id: task.id.isNotEmpty ? task.id : DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
    );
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
    if (_baseUrl != null && _baseUrl.isNotEmpty && _dio != null) {
      try {
        final response = await _dio.put(
          '/$normalizedId',
          data: {
            'title': normalizedTitle.isEmpty ? null : normalizedTitle,
            'completed': completed,
          },
        );

        final decoded = response.data;
        if (decoded is Map<String, dynamic>) {
          return Task.fromJson(decoded);
        }

        return Task(
          id: normalizedId,
          title: normalizedTitle.isEmpty ? '' : normalizedTitle,
          completed: completed,
        );
      } on DioException catch (e) {
        throw _handleDioError(e, 'Unable to update task');
      }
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

    if (_baseUrl != null && _baseUrl.isNotEmpty && _dio != null) {
      try {
        await _dio.delete('/$normalizedId');
        return;
      } on DioException catch (e) {
        throw _handleDioError(e, 'Unable to delete task');
      }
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

  Exception _handleDioError(DioException error, String defaultMessage) {
    final statusCode = error.response?.statusCode;

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        error.error is SocketException) {
      return const SocketException(
        'Could not reach the backend. Make sure the server is running and the URL is correct.',
      );
    }

    return HttpException(defaultMessage, statusCode ?? 500);
  }
}

class HttpException implements Exception {
  const HttpException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  String toString() => '$message (status $statusCode)';
}
