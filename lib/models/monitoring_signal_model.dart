import 'package:flutter/material.dart';
import '../core/engine/monitoring_engine.dart';

enum AlertState {
  newAlert,
  acknowledged,
  inReview,
  followUpRequired,
  resolved,
}

extension AlertStateExtension on AlertState {
  String get displayName {
    switch (this) {
      case AlertState.newAlert:
        return 'New Alert';
      case AlertState.acknowledged:
        return 'Acknowledged';
      case AlertState.inReview:
        return 'In Review';
      case AlertState.followUpRequired:
        return 'Follow-Up Required';
      case AlertState.resolved:
        return 'Resolved';
    }
  }

  Color get color {
    switch (this) {
      case AlertState.newAlert:
        return Colors.red;
      case AlertState.acknowledged:
        return Colors.amber.shade800;
      case AlertState.inReview:
        return Colors.blue;
      case AlertState.followUpRequired:
        return Colors.deepOrange;
      case AlertState.resolved:
        return Colors.green;
    }
  }

  IconData get icon {
    switch (this) {
      case AlertState.newAlert:
        return Icons.warning_rounded;
      case AlertState.acknowledged:
        return Icons.visibility_rounded;
      case AlertState.inReview:
        return Icons.pending_actions_rounded;
      case AlertState.followUpRequired:
        return Icons.assignment_late_rounded;
      case AlertState.resolved:
        return Icons.check_circle_rounded;
    }
  }
}

enum AlertPriority {
  low,
  medium,
  high,
  urgent,
}

extension AlertPriorityExtension on AlertPriority {
  String get displayName {
    switch (this) {
      case AlertPriority.low:
        return 'Low';
      case AlertPriority.medium:
        return 'Medium';
      case AlertPriority.high:
        return 'High';
      case AlertPriority.urgent:
        return 'Urgent';
    }
  }

  Color get color {
    switch (this) {
      case AlertPriority.low:
        return Colors.blue;
      case AlertPriority.medium:
        return Colors.amber.shade700;
      case AlertPriority.high:
        return Colors.orange.shade800;
      case AlertPriority.urgent:
        return Colors.red.shade700;
    }
  }
}

class MonitoringSignalModel {
  final String id;
  final String patientId;
  final String patientName;
  final String metricName;
  final String currentValue;
  final String? previousValue;
  final String? deltaSummary;
  final MonitoringStatus status;
  final String message;
  final String guidance;
  final DateTime createdAt;
  final bool isReviewed;
  final DateTime? reviewedAt;
  final String? reviewedBy;

  // Phase 2 Extensions
  final AlertState alertState;
  final AlertPriority priority;

  const MonitoringSignalModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.metricName,
    required this.currentValue,
    this.previousValue,
    this.deltaSummary,
    required this.status,
    required this.message,
    required this.guidance,
    required this.createdAt,
    this.isReviewed = false,
    this.reviewedAt,
    this.reviewedBy,
    this.alertState = AlertState.newAlert,
    this.priority = AlertPriority.medium,
  });

  MonitoringSignalModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? metricName,
    String? currentValue,
    String? previousValue,
    String? deltaSummary,
    MonitoringStatus? status,
    String? message,
    String? guidance,
    DateTime? createdAt,
    bool? isReviewed,
    DateTime? reviewedAt,
    String? reviewedBy,
    AlertState? alertState,
    AlertPriority? priority,
  }) {
    return MonitoringSignalModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      metricName: metricName ?? this.metricName,
      currentValue: currentValue ?? this.currentValue,
      previousValue: previousValue ?? this.previousValue,
      deltaSummary: deltaSummary ?? this.deltaSummary,
      status: status ?? this.status,
      message: message ?? this.message,
      guidance: guidance ?? this.guidance,
      createdAt: createdAt ?? this.createdAt,
      isReviewed: isReviewed ?? this.isReviewed,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      alertState: alertState ?? this.alertState,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'metricName': metricName,
        'currentValue': currentValue,
        'previousValue': previousValue,
        'deltaSummary': deltaSummary,
        'status': status.name,
        'message': message,
        'guidance': guidance,
        'createdAt': createdAt.toIso8601String(),
        'isReviewed': isReviewed,
        'reviewedAt': reviewedAt?.toIso8601String(),
        'reviewedBy': reviewedBy,
        'alertState': alertState.name,
        'priority': priority.name,
      };

  factory MonitoringSignalModel.fromJson(Map<String, dynamic> json) {
    final status = MonitoringStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => MonitoringStatus.requiresReview,
    );
    final isRev = json['isReviewed'] as bool? ?? false;

    return MonitoringSignalModel(
      id: json['id'] as String,
      patientId: json['patientId'] as String,
      patientName: json['patientName'] as String,
      metricName: json['metricName'] as String,
      currentValue: json['currentValue'] as String,
      previousValue: json['previousValue'] as String?,
      deltaSummary: json['deltaSummary'] as String?,
      status: status,
      message: json['message'] as String,
      guidance: json['guidance'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isReviewed: isRev,
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.parse(json['reviewedAt'] as String)
          : null,
      reviewedBy: json['reviewedBy'] as String?,
      alertState: json['alertState'] != null
          ? AlertState.values.firstWhere(
              (e) => e.name == json['alertState'],
              orElse: () => isRev ? AlertState.resolved : AlertState.newAlert,
            )
          : (isRev ? AlertState.resolved : AlertState.newAlert),
      priority: json['priority'] != null
          ? AlertPriority.values.firstWhere(
              (e) => e.name == json['priority'],
              orElse: () => status == MonitoringStatus.requiresReview
                  ? AlertPriority.urgent
                  : AlertPriority.medium,
            )
          : (status == MonitoringStatus.requiresReview
              ? AlertPriority.urgent
              : AlertPriority.medium),
    );
  }
}
