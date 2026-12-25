enum HistoryEventType {
  enrollment,
  healthReading,
  deviceSync,
  devicePaired,
  monitoringSignal,
  signalTriggered,
  clinicianReview,
  followUpCreated,
  followUpCompleted,
  taskCompleted,
  caregiverAssigned,
  communication,
  caregiverAction,
  planCreated,
  planModified,
}

extension HistoryEventTypeExtension on HistoryEventType {
  String get displayName {
    switch (this) {
      case HistoryEventType.enrollment:
        return 'Patient Intake';
      case HistoryEventType.healthReading:
        return 'Observation Logged';
      case HistoryEventType.deviceSync:
        return 'Device Telemetry';
      case HistoryEventType.devicePaired:
        return 'Device Paired';
      case HistoryEventType.monitoringSignal:
      case HistoryEventType.signalTriggered:
        return 'Monitoring Signal';
      case HistoryEventType.clinicianReview:
        return 'Clinical Review';
      case HistoryEventType.followUpCreated:
        return 'Follow-Up Created';
      case HistoryEventType.followUpCompleted:
      case HistoryEventType.taskCompleted:
        return 'Follow-Up Completed';
      case HistoryEventType.caregiverAssigned:
        return 'Caregiver Assigned';
      case HistoryEventType.communication:
        return 'Message';
      case HistoryEventType.caregiverAction:
        return 'Caregiver Action';
      case HistoryEventType.planCreated:
        return 'Care Plan Activated';
      case HistoryEventType.planModified:
        return 'Plan Updated';
    }
  }
}

class PatientHistoryEventModel {
  final String id;
  final String patientId;
  final HistoryEventType eventType;
  final String title;
  final String description;
  final String actor;
  final DateTime timestamp;

  const PatientHistoryEventModel({
    required this.id,
    required this.patientId,
    HistoryEventType? eventType,
    HistoryEventType? type,
    required this.title,
    required this.description,
    String? actor,
    String? actorName,
    required this.timestamp,
  })  : eventType = eventType ?? type ?? HistoryEventType.healthReading,
        actor = actor ?? actorName ?? 'Care Team';

  HistoryEventType get type => eventType;
  String get actorName => actor;

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'eventType': eventType.name,
        'title': title,
        'description': description,
        'actor': actor,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PatientHistoryEventModel.fromJson(Map<String, dynamic> json) =>
      PatientHistoryEventModel(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        eventType: HistoryEventType.values.firstWhere(
          (e) => e.name == (json['eventType'] ?? json['type']),
          orElse: () => HistoryEventType.healthReading,
        ),
        title: json['title'] as String,
        description: json['description'] as String,
        actor: json['actor'] as String? ?? 'Care Team',
        timestamp: DateTime.parse(json['timestamp'] as String),
      );
}
