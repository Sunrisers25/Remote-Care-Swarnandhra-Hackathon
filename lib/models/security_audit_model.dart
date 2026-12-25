/// Immutable security audit event recording sensitive healthcare actions
/// for regulatory compliance (HIPAA, HITECH, GDPR).
class SecurityAuditEvent {
  final String id;
  final DateTime timestamp;
  final String userId;
  final String userName;
  final String role;
  final String organizationId;
  final String action; // e.g. "LOGIN", "PATIENT_VIEW", "CARE_PLAN_UPDATE", "SIGNAL_RESOLVE", "DATA_EXPORT"
  final String resource; // e.g. "Patient/p_alex", "MonitoringPlan/plan_alex", "Report/rpm_monthly"
  final String result; // "SUCCESS", "DENIED", "ERROR"
  final String? details;
  final String ipAddress;

  const SecurityAuditEvent({
    required this.id,
    required this.timestamp,
    required this.userId,
    required this.userName,
    required this.role,
    required this.organizationId,
    required this.action,
    required this.resource,
    required this.result,
    this.details,
    this.ipAddress = '127.0.0.1',
  });

  bool get isSuccess => result == 'SUCCESS';
  bool get isDenied => result == 'DENIED';

  Map<String, dynamic> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'userId': userId,
        'userName': userName,
        'role': role,
        'organizationId': organizationId,
        'action': action,
        'resource': resource,
        'result': result,
        'details': details,
        'ipAddress': ipAddress,
      };

  factory SecurityAuditEvent.fromJson(Map<String, dynamic> json) =>
      SecurityAuditEvent(
        id: json['id'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        userId: json['userId'] as String,
        userName: json['userName'] as String,
        role: json['role'] as String,
        organizationId: json['organizationId'] as String,
        action: json['action'] as String,
        resource: json['resource'] as String,
        result: json['result'] as String,
        details: json['details'] as String?,
        ipAddress: json['ipAddress'] as String? ?? '127.0.0.1',
      );
}
