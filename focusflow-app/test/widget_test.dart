import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:test/main.dart';
import 'package:test/services/storage_service.dart';
import 'mock_shared_preferences.dart';

void main() {
  late StorageService storageService;

  setUp(() async {
    final prefs = MockSharedPreferences();
    await prefs.clear();
    storageService = StorageService(sharedPreferences: prefs);
  });

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(MyApp(storageService: storageService));
    await tester.pumpAndSettle();
  }

  testWidgets('can add and complete a task', (WidgetTester tester) async {
    await pumpApp(tester);

    expect(find.text('FocusFlow'), findsOneWidget);
    expect(find.textContaining('completed'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('task_input_field')), 'Write a plan');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('task_checkbox')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('task_checkbox')));
    await tester.pumpAndSettle();

    expect(tester.widget<Checkbox>(find.byKey(const ValueKey('task_checkbox'))).value, isTrue);
  });

  testWidgets('can delete a task', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.enterText(find.byKey(const ValueKey('task_input_field')), 'Delete me');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('task_delete_button')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('task_delete_button')));
    await tester.pumpAndSettle();

    expect(find.text('Delete me'), findsNothing);
  });

  testWidgets('can open the insights screen', (WidgetTester tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('View insights'));
    await tester.pumpAndSettle();

    expect(find.text('Focus insights'), findsOneWidget);
  });
}
