enum UserRole {
  patient,
  healthcare,
  clinician,
  caregiver,
  nurse,
  monitoringStaff,
  admin,
}

extension UserRoleExtension on UserRole {
  String get displayName {
    switch (this) {
      case UserRole.patient:
        return 'Patient';
      case UserRole.healthcare:
      case UserRole.clinician:
        return 'Clinician';
      case UserRole.caregiver:
        return 'Caregiver';
      case UserRole.nurse:
        return 'Care Nurse';
      case UserRole.monitoringStaff:
        return 'Monitoring Staff';
      case UserRole.admin:
        return 'System Admin';
    }
  }

  bool get isPatient => this == UserRole.patient;
  bool get isCaregiver => this == UserRole.caregiver;
  bool get isHealthcare =>
      this == UserRole.healthcare ||
      this == UserRole.clinician ||
      this == UserRole.nurse ||
      this == UserRole.monitoringStaff ||
      this == UserRole.admin;
  bool get isClinician =>
      this == UserRole.clinician || this == UserRole.healthcare;
  bool get isNurse => this == UserRole.nurse;
  bool get isAdmin => this == UserRole.admin;

  bool get canModifyPlans => isClinician || isAdmin;
  bool get canEnrollPatients => isHealthcare;
  bool get canResolveAlerts => isClinician || isNurse;
  bool get canSubmitObservations => isPatient || isCaregiver || isHealthcare;
}

class UserModel {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? linkedPatientId;
  final String? title; // e.g. "Dr. Sarah Chen, MD" or "Alex Rivera"
  final String? organizationId;
  final String? clinicId;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.linkedPatientId,
    this.title,
    this.organizationId = 'org_metro_health',
    this.clinicId = 'clinic_cardio_center',
  });

  bool get isClinicalStaff => role.isHealthcare;
  bool get isPatient => role.isPatient;
  bool get isCaregiver => role.isCaregiver;
  bool get isClinician => role.isClinician;
  bool get isNurse => role.isNurse;
  bool get isAdmin => role.isAdmin;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role.name,
        'linkedPatientId': linkedPatientId,
        'title': title,
        'organizationId': organizationId,
        'clinicId': clinicId,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: UserRole.values.firstWhere(
          (e) => e.name == json['role'],
          orElse: () => UserRole.patient,
        ),
        linkedPatientId: json['linkedPatientId'] as String?,
        title: json['title'] as String?,
        organizationId: json['organizationId'] as String? ?? 'org_metro_health',
        clinicId: json['clinicId'] as String? ?? 'clinic_cardio_center',
      );
}
