import 'dart:io';
import 'package:cli_task_manager/models/task.dart';
import 'package:cli_task_manager/repositories/json_task_repository.dart';
import 'package:cli_task_manager/services/task_service.dart';
import 'package:cli_task_manager/exceptions/task_exceptions.dart';

void main() async {
  final repository = JsonTaskRepository('data/tasks.json');
  final service = TaskService(repository);

  print('=== Task Manager CLI ===');

  while (true) {
    print('\nOptions: \n[1] Add  \n[2] List  \n[3] Mark Done  \n[4] Delete  \n[5] Exit');
    stdout.write('Choice > ');
    final choice = stdin.readLineSync()?.trim();

    try {
      switch (choice) {
        case '1':
          await _addTaskPrompt(repository);
          break;
        case '2':
          await _listTasksPrompt(service);
          break;
        case '3':
          await _markDonePrompt(repository);
          break;
        case '4':
          await _deleteTaskPrompt(repository);
          break;
        case '5':
          print('Goodbye!');
          exit(0);
              }
    } catch (e) {
      print('Error: $e');
    }
  }
}

Future<void> _addTaskPrompt(JsonTaskRepository repo) async {
  stdout.write('Title > ');
  final title = stdin.readLineSync()?.trim() ?? '';
  if (title.isEmpty) throw InvalidTaskDataException('Title cannot be empty.');

  stdout.write('Priority (low/medium/high) [medium] > ');
  final priorityInput = stdin.readLineSync()?.trim().toLowerCase();
  final priority = Priority.values.firstWhere(
    (p) => p.name == priorityInput,
    orElse: () => Priority.medium,
  );

  stdout.write('Deadline (YYYY-MM-DD, optional) > ');
  final dateInput = stdin.readLineSync()?.trim();
  DateTime? deadline = dateInput != null && dateInput.isNotEmpty ? DateTime.tryParse(dateInput) : null;

  stdout.write('Is this an urgent task? (y/N) > ');
  final isUrgent = stdin.readLineSync()?.trim().toLowerCase() == 'y';

  final id = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
  Task newTask;

  if (isUrgent) {
    stdout.write('Urgency reason > ');
    final reason = stdin.readLineSync()?.trim() ?? 'Immediate action needed';
    newTask = UrgentTask(id: id, title: title, priority: Priority.high, deadline: deadline, urgencyReason: reason);
  } else {
    newTask = StandardTask(id: id, title: title, priority: priority, deadline: deadline);
  }

  await repo.add(newTask);
  print('Task created successfully (ID: $id).');
}

Future<void> _listTasksPrompt(TaskService service) async {
  stdout.write('Sort by (priority/date) [priority] > ');
  final sortBy = stdin.readLineSync()?.trim().toLowerCase();
  final sortOption = sortBy == 'date' ? 'date' : 'priority';

  final tasks = await service.getSortedTasks(sortBy: sortOption);
  if (tasks.isEmpty) {
    print('No tasks found.');
    return;
  }

  // Définition des largeurs de colonnes
  const idWidth = 8;
  const titleWidth = 25;
  const priorityWidth = 10;
  const deadlineWidth = 12;
  const statusWidth = 8;

  // Ligne de séparation style MySQL
  final line = '+${'-' * (idWidth + 2)}'
      '+${'-' * (titleWidth + 2)}'
      '+${'-' * (priorityWidth + 2)}'
      '+${'-' * (deadlineWidth + 2)}'
      '+${'-' * (statusWidth + 2)}+';

  // Fonction utilitaire pour tronquer ou ajouter des espaces (pad)
  String formatCell(String text, int width) {
    if (text.length > width) {
      return text.substring(0, width - 3) + '...';
    }
    return text.padRight(width);
  }

  print('\n$line');
  print('| ${formatCell('ID', idWidth)} '
      '| ${formatCell('Title', titleWidth)} '
      '| ${formatCell('Priority', priorityWidth)} '
      '| ${formatCell('Deadline', deadlineWidth)} '
      '| ${formatCell('Status', statusWidth)} |');
  print(line);

  for (var task in tasks) {
    final id = formatCell(task.id, idWidth);
    final title = formatCell(task.title, titleWidth);
    final priority = formatCell(task.priority.name.toUpperCase(), priorityWidth);
    
    final dateStr = task.deadline != null 
        ? task.deadline!.toIso8601String().split('T')[0] 
        : 'N/A';
    final deadline = formatCell(dateStr, deadlineWidth);
    
    final status = formatCell(task.isDone ? 'DONE' : 'PENDING', statusWidth);

    print('| $id | $title | $priority | $deadline | $status |');
  }

  print(line);
  print('${tasks.length} row(s) in set\n');
}

Future<void> _markDonePrompt(JsonTaskRepository repo) async {
  stdout.write('Task ID to mark as done > ');
  final id = stdin.readLineSync()?.trim() ?? '';
  final task = await repo.getById(id);

  if (task == null) throw TaskNotFoundException("No task found with ID $id");

  task.isDone = true;
  await repo.update(task);
  print('Task marked as completed.');
}

Future<void> _deleteTaskPrompt(JsonTaskRepository repo) async {
  stdout.write('Task ID to delete > ');
  final id = stdin.readLineSync()?.trim() ?? '';
  await repo.delete(id);
  print('Task deleted successfully.');
}