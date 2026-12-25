import 'dart:async';

/// Status of queued asynchronous deliveries and integration events
enum DeliveryStatus {
  pending,
  retrying,
  delivered,
  failed,
  deadLetter,
}

class QueuedTask {
  final String id;
  final String type; // e.g. "SMS_NUDGE", "EHR_OBSERVATION_EXPORT", "PUSH_ALERT"
  final Map<String, dynamic> payload;
  final int maxRetries;
  int attemptCount;
  DeliveryStatus status;
  String? lastError;
  DateTime nextAttemptAt;
  DateTime createdAt;

  QueuedTask({
    required this.id,
    required this.type,
    required this.payload,
    this.maxRetries = 3,
    this.attemptCount = 0,
    this.status = DeliveryStatus.pending,
    this.lastError,
    DateTime? nextAttemptAt,
    DateTime? createdAt,
  })  : nextAttemptAt = nextAttemptAt ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  bool get isDeadLetter => status == DeliveryStatus.deadLetter;
  bool get isDelivered => status == DeliveryStatus.delivered;
}

/// Asynchronous event queue with exponential backoff retry logic and Dead-Letter Queue (DLQ)
class RetryQueue {
  static final List<QueuedTask> _tasks = [];
  static final List<QueuedTask> _deadLetterQueue = [];

  static List<QueuedTask> get activeTasks => List.unmodifiable(_tasks);
  static List<QueuedTask> get deadLetterTasks => List.unmodifiable(_deadLetterQueue);

  /// Enqueues a new asynchronous delivery task
  static QueuedTask enqueue({
    required String type,
    required Map<String, dynamic> payload,
    int maxRetries = 3,
  }) {
    final task = QueuedTask(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}_${_tasks.length}',
      type: type,
      payload: payload,
      maxRetries: maxRetries,
    );
    _tasks.add(task);
    return task;
  }

  /// Simulates task processing with retry and dead-letter handling
  static Future<bool> processTask(
    QueuedTask task,
    Future<bool> Function(Map<String, dynamic> payload) executor,
  ) async {
    task.attemptCount++;
    try {
      final success = await executor(task.payload);
      if (success) {
        task.status = DeliveryStatus.delivered;
        return true;
      } else {
        throw Exception('Downstream delivery returned false');
      }
    } catch (e) {
      task.lastError = e.toString();
      if (task.attemptCount >= task.maxRetries) {
        task.status = DeliveryStatus.deadLetter;
        _tasks.remove(task);
        _deadLetterQueue.add(task);
      } else {
        task.status = DeliveryStatus.retrying;
        // Exponential backoff: 2^(attempts) seconds
        final delaySeconds = 1 << task.attemptCount;
        task.nextAttemptAt = DateTime.now().add(Duration(seconds: delaySeconds));
      }
      return false;
    }
  }

  /// Manually re-drives a task from the dead-letter queue
  static void redriveDeadLetterTask(String taskId) {
    final index = _deadLetterQueue.indexWhere((t) => t.id == taskId);
    if (index != -1) {
      final task = _deadLetterQueue.removeAt(index);
      task.status = DeliveryStatus.pending;
      task.attemptCount = 0;
      task.lastError = null;
      task.nextAttemptAt = DateTime.now();
      _tasks.add(task);
    }
  }

  /// Clears queues for demo resets
  static void clear() {
    _tasks.clear();
    _deadLetterQueue.clear();
  }
}
