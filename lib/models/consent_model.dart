/// Represents a formal patient consent record under HIPAA / GDPR regulations
/// for remote data collection, telehealth recording, and caregiver access.
enum ConsentStatus {
  granted,
  revoked,
  pending,
}

enum ConsentType {
  rpmMonitoring,
  telehealthRecording,
  caregiverAccess,
  researchDataSharing,
}

class ConsentRecord {
  final String id;
  final String patientId;
  final ConsentType consentType;
  final String purpose;
  final ConsentStatus status;
  final DateTime timestamp;
  final String version;
  final DateTime? revokedTimestamp;
  final String source; // e.g. "Patient Mobile App", "Clinical Intake Portal", "Signed Form"

  const ConsentRecord({
    required this.id,
    required this.patientId,
    required this.consentType,
    required this.purpose,
    required this.status,
    required this.timestamp,
    required this.version,
    this.revokedTimestamp,
    required this.source,
  });

  bool get isGranted => status == ConsentStatus.granted;
  bool get isRevoked => status == ConsentStatus.revoked;
  bool get isPending => status == ConsentStatus.pending;

  ConsentRecord copyWith({
    String? id,
    String? patientId,
    ConsentType? consentType,
    String? purpose,
    ConsentStatus? status,
    DateTime? timestamp,
    String? version,
    DateTime? revokedTimestamp,
    String? source,
  }) {
    return ConsentRecord(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      consentType: consentType ?? this.consentType,
      purpose: purpose ?? this.purpose,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      version: version ?? this.version,
      revokedTimestamp: revokedTimestamp ?? this.revokedTimestamp,
      source: source ?? this.source,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'consentType': consentType.name,
        'purpose': purpose,
        'status': status.name,
        'timestamp': timestamp.toIso8601String(),
        'version': version,
        'revokedTimestamp': revokedTimestamp?.toIso8601String(),
        'source': source,
      };

  factory ConsentRecord.fromJson(Map<String, dynamic> json) => ConsentRecord(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        consentType: ConsentType.values.firstWhere(
          (e) => e.name == json['consentType'],
          orElse: () => ConsentType.rpmMonitoring,
        ),
        purpose: json['purpose'] as String,
        status: ConsentStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => ConsentStatus.pending,
        ),
        timestamp: DateTime.parse(json['timestamp'] as String),
        version: json['version'] as String? ?? 'v1.0',
        revokedTimestamp: json['revokedTimestamp'] != null
            ? DateTime.parse(json['revokedTimestamp'] as String)
            : null,
        source: json['source'] as String? ?? 'Patient Mobile App',
      );
}
