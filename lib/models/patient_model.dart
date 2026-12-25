import '../core/engine/monitoring_engine.dart';

class PatientModel {
  final String id;
  final String name;
  final int age;
  final String gender;
  final String primaryCondition;
  final MonitoringStatus status;
  final String latestReadingSummary;
  final DateTime lastUpdated;
  final String phone;
  final String email;
  final String assignedClinician;

  // Phase 2 Extensions
  final String? dateOfBirth;
  final String? address;
  final String? emergencyContact;
  final String monitoringProgram;
  final String? assignedNurse;
  final String? caregiverName;
  final String? caregiverPhone;
  final String? caregiverEmail;
  final String? activePlanId;
  final bool isReadingMissing;
  final DateTime? lastSync;
  final String? notes;

  // Phase 3 Extensions
  final String? organizationId;
  final String? clinicId;
  final String? primaryCaregiverId;
  final String? medicalRecordNumber;
  final String consentStatus; // 'granted', 'revoked', 'pending'

  const PatientModel({
    required this.id,
    required this.name,
    required this.age,
    required this.gender,
    required this.primaryCondition,
    required this.status,
    required this.latestReadingSummary,
    required this.lastUpdated,
    required this.phone,
    required this.email,
    required this.assignedClinician,
    this.dateOfBirth,
    this.address,
    this.emergencyContact,
    this.monitoringProgram = 'Hypertension RPM',
    this.assignedNurse,
    this.caregiverName,
    this.caregiverPhone,
    this.caregiverEmail,
    this.activePlanId,
    this.isReadingMissing = false,
    this.lastSync,
    this.notes,
    this.organizationId = 'org_metro_health',
    this.clinicId = 'clinic_cardio_center',
    this.primaryCaregiverId,
    this.medicalRecordNumber,
    this.consentStatus = 'granted',
  });

  PatientModel copyWith({
    String? id,
    String? name,
    int? age,
    String? gender,
    String? primaryCondition,
    MonitoringStatus? status,
    String? latestReadingSummary,
    DateTime? lastUpdated,
    String? phone,
    String? email,
    String? assignedClinician,
    String? dateOfBirth,
    String? address,
    String? emergencyContact,
    String? monitoringProgram,
    String? assignedNurse,
    String? caregiverName,
    String? caregiverPhone,
    String? caregiverEmail,
    String? activePlanId,
    bool? isReadingMissing,
    DateTime? lastSync,
    String? notes,
    String? organizationId,
    String? clinicId,
    String? primaryCaregiverId,
    String? medicalRecordNumber,
    String? consentStatus,
  }) {
    return PatientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      primaryCondition: primaryCondition ?? this.primaryCondition,
      status: status ?? this.status,
      latestReadingSummary: latestReadingSummary ?? this.latestReadingSummary,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      assignedClinician: assignedClinician ?? this.assignedClinician,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      monitoringProgram: monitoringProgram ?? this.monitoringProgram,
      assignedNurse: assignedNurse ?? this.assignedNurse,
      caregiverName: caregiverName ?? this.caregiverName,
      caregiverPhone: caregiverPhone ?? this.caregiverPhone,
      caregiverEmail: caregiverEmail ?? this.caregiverEmail,
      activePlanId: activePlanId ?? this.activePlanId,
      isReadingMissing: isReadingMissing ?? this.isReadingMissing,
      lastSync: lastSync ?? this.lastSync,
      notes: notes ?? this.notes,
      organizationId: organizationId ?? this.organizationId,
      clinicId: clinicId ?? this.clinicId,
      primaryCaregiverId: primaryCaregiverId ?? this.primaryCaregiverId,
      medicalRecordNumber: medicalRecordNumber ?? this.medicalRecordNumber,
      consentStatus: consentStatus ?? this.consentStatus,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'gender': gender,
        'primaryCondition': primaryCondition,
        'status': status.name,
        'latestReadingSummary': latestReadingSummary,
        'lastUpdated': lastUpdated.toIso8601String(),
        'phone': phone,
        'email': email,
        'assignedClinician': assignedClinician,
        'dateOfBirth': dateOfBirth,
        'address': address,
        'emergencyContact': emergencyContact,
        'monitoringProgram': monitoringProgram,
        'assignedNurse': assignedNurse,
        'caregiverName': caregiverName,
        'caregiverPhone': caregiverPhone,
        'caregiverEmail': caregiverEmail,
        'activePlanId': activePlanId,
        'isReadingMissing': isReadingMissing,
        'lastSync': lastSync?.toIso8601String(),
        'notes': notes,
        'organizationId': organizationId,
        'clinicId': clinicId,
        'primaryCaregiverId': primaryCaregiverId,
        'medicalRecordNumber': medicalRecordNumber,
        'consentStatus': consentStatus,
      };

  factory PatientModel.fromJson(Map<String, dynamic> json) => PatientModel(
        id: json['id'] as String,
        name: json['name'] as String,
        age: json['age'] as int,
        gender: json['gender'] as String,
        primaryCondition: json['primaryCondition'] as String,
        status: MonitoringStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => MonitoringStatus.normal,
        ),
        latestReadingSummary: json['latestReadingSummary'] as String,
        lastUpdated: DateTime.parse(json['lastUpdated'] as String),
        phone: json['phone'] as String,
        email: json['email'] as String,
        assignedClinician: json['assignedClinician'] as String,
        dateOfBirth: json['dateOfBirth'] as String?,
        address: json['address'] as String?,
        emergencyContact: json['emergencyContact'] as String?,
        monitoringProgram:
            json['monitoringProgram'] as String? ?? 'Hypertension RPM',
        assignedNurse: json['assignedNurse'] as String?,
        caregiverName: json['caregiverName'] as String?,
        caregiverPhone: json['caregiverPhone'] as String?,
        caregiverEmail: json['caregiverEmail'] as String?,
        activePlanId: json['activePlanId'] as String?,
        isReadingMissing: json['isReadingMissing'] as bool? ?? false,
        lastSync: json['lastSync'] != null
            ? DateTime.parse(json['lastSync'] as String)
            : null,
        notes: json['notes'] as String?,
        organizationId:
            json['organizationId'] as String? ?? 'org_metro_health',
        clinicId: json['clinicId'] as String? ?? 'clinic_cardio_center',
        primaryCaregiverId: json['primaryCaregiverId'] as String?,
        medicalRecordNumber: json['medicalRecordNumber'] as String?,
        consentStatus: json['consentStatus'] as String? ?? 'granted',
      );
}
