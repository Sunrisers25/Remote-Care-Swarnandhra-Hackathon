import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/follow_up_task_model.dart';
import '../repositories/task_repository.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;
  static const _uuid = Uuid();

  List<FollowUpTaskModel> _tasks = [];
  bool _isLoading = false;

  TaskProvider(this._repository) {
    loadTasks();
  }

  List<FollowUpTaskModel> get allTasks => _tasks;
  List<FollowUpTaskModel> get pendingTasks =>
      _tasks.where((t) => t.status == TaskStatus.pending).toList();
  List<FollowUpTaskModel> get activeTasks =>
      _tasks.where((t) => t.status == TaskStatus.pending || t.status == TaskStatus.inProgress).toList();
  List<FollowUpTaskModel> get completedTasks =>
      _tasks.where((t) => t.status == TaskStatus.completed).toList();
  int get pendingCount => pendingTasks.length;
  int get activeCount => activeTasks.length;
  bool get isLoading => _isLoading;

  void loadTasks() {
    _isLoading = true;
    notifyListeners();
    _tasks = _repository.getAllTasks();
    _isLoading = false;
    notifyListeners();
  }

  List<FollowUpTaskModel> getTasksForPatient(String patientId) {
    return _tasks.where((t) => t.patientId == patientId).toList();
  }

  Future<void> createTask({
    required String patientId,
    required String patientName,
    required TaskType taskType,
    required TaskPriority priority,
    required DateTime dueDate,
    required String notes,
    String? assignedTo,
  }) async {
    _isLoading = true;
    notifyListeners();

    final task = FollowUpTaskModel(
      id: _uuid.v4(),
      patientId: patientId,
      patientName: patientName,
      taskType: taskType,
      priority: priority,
      dueDate: dueDate,
      notes: notes,
      status: TaskStatus.pending,
      createdAt: DateTime.now(),
      assignedTo: assignedTo ?? 'Dr. Sarah Chen, MD',
    );

    await _repository.addTask(task);
    loadTasks();
  }

  Future<void> completeTask(String taskId) async {
    await _repository.completeTask(taskId);
    loadTasks();
  }

  Future<void> updateTaskStatus(String taskId, TaskStatus status) async {
    await _repository.updateTaskStatus(taskId, status);
    loadTasks();
  }
}
