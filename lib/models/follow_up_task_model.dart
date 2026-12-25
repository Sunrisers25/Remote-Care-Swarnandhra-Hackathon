import 'package:flutter/material.dart';

enum TaskType {
  callPatient,
  reviewReading,
  checkAdherence,
  scheduleAppointment,
  medicationAdjustment,
  deviceSupport,
  other,
}

extension TaskTypeExtension on TaskType {
  String get displayName {
    switch (this) {
      case TaskType.callPatient:
        return 'Call Patient';
      case TaskType.reviewReading:
        return 'Review Reading';
      case TaskType.checkAdherence:
        return 'Check Adherence';
      case TaskType.scheduleAppointment:
        return 'Schedule Appointment';
      case TaskType.medicationAdjustment:
        return 'Medication Adjustment';
      case TaskType.deviceSupport:
        return 'Device Support';
      case TaskType.other:
        return 'Other Action';
    }
  }

  IconData get icon {
    switch (this) {
      case TaskType.callPatient:
        return Icons.phone_callback_rounded;
      case TaskType.reviewReading:
        return Icons.rate_review_rounded;
      case TaskType.checkAdherence:
        return Icons.fact_check_rounded;
      case TaskType.scheduleAppointment:
        return Icons.event_available_rounded;
      case TaskType.medicationAdjustment:
        return Icons.medication_rounded;
      case TaskType.deviceSupport:
        return Icons.devices_other_rounded;
      case TaskType.other:
        return Icons.assignment_rounded;
    }
  }
}

enum TaskPriority {
  normal,
  high,
  urgent,
}

extension TaskPriorityExtension on TaskPriority {
  String get displayName {
    switch (this) {
      case TaskPriority.normal:
        return 'Normal';
      case TaskPriority.high:
        return 'High';
      case TaskPriority.urgent:
        return 'Urgent';
    }
  }

  Color get color {
    switch (this) {
      case TaskPriority.normal:
        return Colors.blue;
      case TaskPriority.high:
        return Colors.orange.shade800;
      case TaskPriority.urgent:
        return Colors.red.shade700;
    }
  }
}

enum TaskStatus {
  pending,
  inProgress,
  completed,
  cancelled,
  overdue,
}

extension TaskStatusExtension on TaskStatus {
  String get displayName {
    switch (this) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.inProgress:
        return 'In Progress';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.cancelled:
        return 'Cancelled';
      case TaskStatus.overdue:
        return 'Overdue';
    }
  }

  bool get isCompleted => this == TaskStatus.completed;
  bool get isActive =>
      this == TaskStatus.pending || this == TaskStatus.inProgress;

  Color get color {
    switch (this) {
      case TaskStatus.pending:
        return Colors.amber.shade800;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.cancelled:
        return Colors.grey;
      case TaskStatus.overdue:
        return Colors.red;
    }
  }
}

class FollowUpTaskModel {
  final String id;
  final String patientId;
  final String patientName;
  final TaskType taskType;
  final TaskPriority priority;
  final DateTime dueDate;
  final String notes;
  final TaskStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? assignedTo;

  const FollowUpTaskModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.taskType,
    required this.priority,
    required this.dueDate,
    required this.notes,
    this.status = TaskStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.assignedTo,
  });

  bool get isCompleted => status == TaskStatus.completed;
  String get title => '${taskType.displayName}: $patientName';

  FollowUpTaskModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    TaskType? taskType,
    TaskPriority? priority,
    DateTime? dueDate,
    String? notes,
    TaskStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? assignedTo,
  }) {
    return FollowUpTaskModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      taskType: taskType ?? this.taskType,
      priority: priority ?? this.priority,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      assignedTo: assignedTo ?? this.assignedTo,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'taskType': taskType.name,
        'priority': priority.name,
        'dueDate': dueDate.toIso8601String(),
        'notes': notes,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'assignedTo': assignedTo,
      };

  factory FollowUpTaskModel.fromJson(Map<String, dynamic> json) =>
      FollowUpTaskModel(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        patientName: json['patientName'] as String,
        taskType: TaskType.values.firstWhere(
          (e) => e.name == json['taskType'],
          orElse: () => TaskType.callPatient,
        ),
        priority: TaskPriority.values.firstWhere(
          (e) => e.name == json['priority'],
          orElse: () => TaskPriority.normal,
        ),
        dueDate: DateTime.parse(json['dueDate'] as String),
        notes: json['notes'] as String? ?? '',
        status: TaskStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => TaskStatus.pending,
        ),
        createdAt: DateTime.parse(json['createdAt'] as String),
        completedAt: json['completedAt'] != null
            ? DateTime.parse(json['completedAt'] as String)
            : null,
        assignedTo: json['assignedTo'] as String?,
      );
}
