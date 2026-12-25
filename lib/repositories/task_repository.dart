import '../models/follow_up_task_model.dart';
import '../services/storage_service.dart';

class TaskRepository {
  final StorageService _storage;

  TaskRepository(this._storage);

  List<FollowUpTaskModel> getAllTasks() {
    final list = _storage.getTasks();
    list.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    return list;
  }

  List<FollowUpTaskModel> getTasksForPatient(String patientId) {
    final all = getAllTasks();
    return all.where((t) => t.patientId == patientId).toList();
  }

  List<FollowUpTaskModel> getPendingTasks() {
    final all = getAllTasks();
    return all.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).toList();
  }

  int getPendingCount() {
    return getPendingTasks().length;
  }

  Future<void> addTask(FollowUpTaskModel task) async {
    final all = _storage.getTasks();
    all.insert(0, task);
    await _storage.saveTasks(all);
  }

  Future<void> completeTask(String taskId) async {
    await updateTaskStatus(taskId, TaskStatus.completed);
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus newStatus) async {
    final all = _storage.getTasks();
    final index = all.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = all[index];
      all[index] = task.copyWith(
        status: newStatus,
        completedAt: newStatus == TaskStatus.completed ? DateTime.now() : null,
      );
      await _storage.saveTasks(all);
    }
  }
}
