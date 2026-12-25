/// Complete lifecycle audit record for clinical monitoring signals & alerts
enum AlertLifecycleAction {
  signalCreated,
  acknowledged,
  assigned,
  reviewed,
  followUpCreated,
  followUpCompleted,
  resolved,
  escalated,
  falseAlarmFlagged,
}

class AlertAuditRecord {
  final String id;
  final String signalId;
  final AlertLifecycleAction action;
  final String actorId;
  final String actorName;
  final String actorRole;
  final DateTime timestamp;
  final String? ruleEvaluated;
  final String? reviewReason; // e.g. "Verified hypertensive spike; dispatched nurse", "Patient coughed during BP cuff inflation - false alarm"
  final String? followUpTaskId;

  const AlertAuditRecord({
    required this.id,
    required this.signalId,
    required this.action,
    required this.actorId,
    required this.actorName,
    required this.actorRole,
    required this.timestamp,
    this.ruleEvaluated,
    this.reviewReason,
    this.followUpTaskId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'signalId': signalId,
        'action': action.name,
        'actorId': actorId,
        'actorName': actorName,
        'actorRole': actorRole,
        'timestamp': timestamp.toIso8601String(),
        'ruleEvaluated': ruleEvaluated,
        'reviewReason': reviewReason,
        'followUpTaskId': followUpTaskId,
      };

  factory AlertAuditRecord.fromJson(Map<String, dynamic> json) =>
      AlertAuditRecord(
        id: json['id'] as String,
        signalId: json['signalId'] as String,
        action: AlertLifecycleAction.values.firstWhere(
          (e) => e.name == json['action'],
          orElse: () => AlertLifecycleAction.signalCreated,
        ),
        actorId: json['actorId'] as String,
        actorName: json['actorName'] as String,
        actorRole: json['actorRole'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        ruleEvaluated: json['ruleEvaluated'] as String?,
        reviewReason: json['reviewReason'] as String?,
        followUpTaskId: json['followUpTaskId'] as String?,
      );
}
