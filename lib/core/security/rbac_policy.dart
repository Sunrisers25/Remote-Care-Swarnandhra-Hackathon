import '../../models/patient_model.dart';
import '../../models/user_model.dart';

/// Exception thrown when role-based access control or object-level authorization fails
class RbacSecurityException implements Exception {
  final String message;
  final String? requiredRole;
  final String? attemptedAction;

  const RbacSecurityException(
    this.message, {
    this.requiredRole,
    this.attemptedAction,
  });

  @override
  String toString() => 'RbacSecurityException: $message';
}

/// Exception thrown when cross-organization / cross-tenant data access is detected
class TenantAccessDeniedException implements Exception {
  final String userOrgId;
  final String targetOrgId;

  const TenantAccessDeniedException({
    required this.userOrgId,
    required this.targetOrgId,
  });

  @override
  String toString() =>
      'TenantAccessDeniedException: Cross-organization access denied between User Org "$userOrgId" and Target Org "$targetOrgId"';
}

/// Centralized Role-Based Access Control (RBAC) and Tenant Boundary Policy Engine
class RbacPolicy {
  /// Checks if a user has permission to view a specific patient's record
  static bool canViewPatient({
    required UserModel user,
    required PatientModel patient,
  }) {
    // 1. Enforce Tenant Isolation (except system admin with cross-tenant ops)
    if (!user.isAdmin && user.organizationId != null && patient.organizationId != null) {
      if (user.organizationId != patient.organizationId) {
        return false;
      }
    }

    // 2. Role-specific object authorization
    switch (user.role) {
      case UserRole.patient:
        // Patients can only view their own record
        return user.linkedPatientId == patient.id;

      case UserRole.caregiver:
        // Caregivers can only view their assigned patient
        return user.linkedPatientId == patient.id ||
            patient.primaryCaregiverId == user.id;

      case UserRole.nurse:
      case UserRole.clinician:
      case UserRole.healthcare:
      case UserRole.monitoringStaff:
      case UserRole.admin:
        // Clinical staff and admins can access patients within their authorized organization/clinic
        return true;
    }
  }

  /// Verifies permission or throws RbacSecurityException
  static void requireViewPatientPermission({
    required UserModel user,
    required PatientModel patient,
  }) {
    if (user.organizationId != null &&
        patient.organizationId != null &&
        user.organizationId != patient.organizationId &&
        !user.isAdmin) {
      throw TenantAccessDeniedException(
        userOrgId: user.organizationId!,
        targetOrgId: patient.organizationId!,
      );
    }

    if (!canViewPatient(user: user, patient: patient)) {
      throw RbacSecurityException(
        'Access denied: User ${user.email} (${user.role.name}) cannot access patient ${patient.name} (${patient.id}).',
        requiredRole: 'Authorized Clinical Staff, Assigned Caregiver, or Self',
        attemptedAction: 'viewPatient',
      );
    }
  }

  /// Checks if user can modify care plan targets / thresholds
  static bool canModifyCarePlan(UserModel user) {
    return user.isClinician || user.isAdmin;
  }

  /// Checks if user can resolve clinical signals
  static bool canResolveSignals(UserModel user) {
    return user.isClinician || user.isNurse || user.isAdmin;
  }

  /// Checks if user can administer organizations and user accounts
  static bool canAdministerSystem(UserModel user) {
    return user.isAdmin;
  }

  /// Checks if user can export clinical reports (requires clinician or admin)
  static bool canExportReports(UserModel user) {
    return user.isClinician || user.isNurse || user.isAdmin;
  }

  /// Checks if user can view operational engineering / resilience diagnostics
  static bool canViewEngineeringConsole(UserModel user) {
    return user.isAdmin || user.role == UserRole.monitoringStaff;
  }
}
