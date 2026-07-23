import '../models/task.dart';
import '../repositories/repository.dart';

class TaskService {
  final Repository<Task> repository;

  TaskService(this.repository);

  Future<List<Task>> getSortedTasks({required String sortBy}) async {
    final tasks = await repository.getAll();

    if (sortBy == 'priority') {
      tasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
    } else if (sortBy == 'date') {
      tasks.sort((a, b) {
        if (a.deadline == null) return 1;
        if (b.deadline == null) return -1;
        return a.deadline!.compareTo(b.deadline!);
      });
    }

    return tasks;
  }
}