import 'package:flutter_test/flutter_test.dart';

import 'package:test/models/task.dart';
import 'package:test/services/storage_service.dart';
import 'mock_shared_preferences.dart';

void main() {
  test('deleteTask rejects empty ids', () async {
    final service = StorageService(sharedPreferences: MockSharedPreferences());

    expect(() => service.deleteTask(''), throwsA(isA<ArgumentError>()));
  });

  test('Task.fromJson accepts numeric ids from backend responses', () {
    final task = Task.fromJson({'id': 42, 'title': 'Backend task', 'completed': true});

    expect(task.id, '42');
    expect(task.title, 'Backend task');
    expect(task.completed, isTrue);
  });
}
