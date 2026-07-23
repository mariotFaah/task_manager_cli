import 'dart:io';
import 'package:test/test.dart';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/services/task_service.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';

void main() {
  const testFilePath = 'data/test_tasks.json';
  late JsonTaskRepository repository;
  late TaskService service;

  setUp(() async {
    repository = JsonTaskRepository(testFilePath);
    service = TaskService(repository);
  });

  tearDown(() async {
    final file = File(testFilePath);
    if (await file.exists()) {
      await file.delete();
    }
  });

  test('Add standard task to repository', () async {
    final task = StandardTask(id: '1', title: 'Test Task', priority: Priority.medium);
    await repository.add(task);

    final retrieved = await repository.getById('1');
    expect(retrieved, isNotNull);
    expect(retrieved!.title, equals('Test Task'));
  });

  test('Delete task throws TaskNotFoundException for invalid ID', () async {
    expect(() => repository.delete('999'), throwsA(isA<TaskNotFoundException>()));
  });

  test('Mark task as done updates state correctly', () async {
    final task = StandardTask(id: '2', title: 'Incomplete Task', priority: Priority.low);
    await repository.add(task);

    task.isDone = true;
    await repository.update(task);

    final updated = await repository.getById('2');
    expect(updated!.isDone, isTrue);
  });

  test('UrgentTask serializes and deserializes correctly', () async {
    final urgentTask = UrgentTask(
      id: '3',
      title: 'Fix Bug',
      urgencyReason: 'Production Crash',
    );
    await repository.add(urgentTask);

    final retrieved = await repository.getById('3');
    expect(retrieved, isA<UrgentTask>());
    expect((retrieved as UrgentTask).urgencyReason, equals('Production Crash'));
  });

  test('TaskService sorts tasks by priority correctly', () async {
    await repository.add(StandardTask(id: '1', title: 'Low Priority', priority: Priority.low));
    await repository.add(StandardTask(id: '2', title: 'High Priority', priority: Priority.high));

    final sorted = await service.getSortedTasks(sortBy: 'priority');
    expect(sorted.first.priority, equals(Priority.high));
    expect(sorted.last.priority, equals(Priority.low));
  });

  test('TaskService sorts tasks by date correctly', () async {
    await repository.add(StandardTask(
      id: '1',
      title: 'Far task',
      priority: Priority.medium,
      deadline: DateTime(2026, 12, 31),
    ));
    await repository.add(StandardTask(
      id: '2',
      title: 'Soon task',
      priority: Priority.medium,
      deadline: DateTime(2026, 1, 1),
    ));

    final sorted = await service.getSortedTasks(sortBy: 'date');
    expect(sorted.first.id, equals('2'));
  });
}