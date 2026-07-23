import 'dart:convert';
import 'dart:io';
import '../models/task.dart';
import '../exceptions/task_exceptions.dart';
import 'repository.dart';

class JsonTaskRepository implements Repository<Task> {
  final String filePath;

  JsonTaskRepository(this.filePath);

  Future<File> get _file async {
    final file = File(filePath);
    if (!await file.exists()) {
      await file.create(recursive: true);
      await file.writeAsString('[]');
    }
    return file;
  }

  @override
  Future<List<Task>> getAll() async {
    try {
      final file = await _file;
      final content = await file.readAsString();
      if (content.trim().isEmpty) return [];

      final List<dynamic> jsonList = jsonDecode(content);
      return jsonList.map((data) {
        if (data['type'] == 'urgent') {
          return UrgentTask.fromJson(data);
        }
        return StandardTask.fromJson(data);
      }).toList();
    } catch (e) {
      throw InvalidTaskDataException("Failed to read tasks file: $e");
    }
  }

  @override
  Future<Task?> getById(String id) async {
    final tasks = await getAll();
    try {
      return tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> add(Task item) async {
    final tasks = await getAll();
    tasks.add(item);
    await _saveAll(tasks);
  }

  @override
  Future<void> update(Task item) async {
    final tasks = await getAll();
    final index = tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) {
      throw TaskNotFoundException("Task with ID '${item.id}' not found.");
    }
    tasks[index] = item;
    await _saveAll(tasks);
  }

  @override
  Future<void> delete(String id) async {
    final tasks = await getAll();
    final initialLength = tasks.length;
    tasks.removeWhere((t) => t.id == id);
    
    if (tasks.length == initialLength) {
      throw TaskNotFoundException("Task with ID '$id' not found.");
    }
    await _saveAll(tasks);
  }

  Future<void> _saveAll(List<Task> tasks) async {
    final file = await _file;
    final jsonString = jsonEncode(tasks.map((t) => t.toJson()).toList());
    await file.writeAsString(jsonString);
  }
}