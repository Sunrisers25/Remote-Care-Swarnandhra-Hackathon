import '../core/constants/app_strings.dart';
import '../core/security/auth_manager.dart';
import '../models/user_model.dart';
import 'mock_data_seeder.dart';
import 'storage_service.dart';

class AuthService {
  final StorageService _storageService;

  AuthService(this._storageService);

  UserModel? get currentUser => _storageService.getCurrentUser();

  bool get isAuthenticated => currentUser != null;

  Future<UserModel> login({
    required String email,
    required String password,
    UserRole? requestedRole,
  }) async {
    final cleanEmail = email.trim().toLowerCase();

    // 0. Check Account Lockout Guard
    if (AuthManager.isAccountLocked(cleanEmail)) {
      final remaining = AuthManager.getRemainingLockoutSeconds(cleanEmail);
      throw Exception(
        'Account locked due to 5 consecutive failed login attempts. Retry in ${remaining}s.',
      );
    }

    // Check patient credentials
    if (cleanEmail == AppStrings.demoPatientEmail.toLowerCase()) {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      final user = MockDataSeeder.demoPatientUser;
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Check clinician credentials
    if (cleanEmail == AppStrings.demoClinicianEmail.toLowerCase() ||
        cleanEmail == 'sarah.chen@remotecare.io') {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      final user = MockDataSeeder.demoClinicianUser;
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Check caregiver credentials
    if (cleanEmail == 'caregiver.elena@remotecare.io' ||
        cleanEmail == 'caregiver@remotecare.io') {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      final user = MockDataSeeder.demoCaregiverUser;
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Check nurse credentials
    if (cleanEmail == 'nurse.clara@remotecare.io' ||
        cleanEmail == 'nurse@remotecare.io') {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      final user = MockDataSeeder.demoNurseUser;
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Check admin credentials
    if (cleanEmail == 'admin.marcus@remotecare.io' ||
        cleanEmail == 'admin@remotecare.io') {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      final user = MockDataSeeder.demoAdminUser;
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Check monitoring staff / devops credentials
    if (cleanEmail == 'ops.developer@remotecare.io' ||
        cleanEmail == 'monitoring@remotecare.io') {
      if (password != AppStrings.demoPassword) {
        AuthManager.recordFailedAttempt(cleanEmail);
        throw Exception('Invalid password. For demo, use: ${AppStrings.demoPassword}');
      }
      AuthManager.recordSuccessfulLogin(cleanEmail);
      const user = UserModel(
        id: 'user_monitoring_ops',
        name: 'Alex Developer',
        email: 'ops.developer@remotecare.io',
        role: UserRole.monitoringStaff,
        title: 'Lead Reliability & DevOps Engineer',
      );
      await _storageService.saveCurrentUser(user);
      return user;
    }

    // Allow flexible fallback login with role
    final safeId = 'user_${cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')}';
    final role = requestedRole ?? UserRole.patient;

    UserModel user;
    switch (role) {
      case UserRole.caregiver:
        user = UserModel(
          id: safeId,
          name: 'Caregiver',
          email: cleanEmail,
          role: UserRole.caregiver,
          linkedPatientId: 'p_alex',
          title: 'Primary Caregiver',
        );
        break;
      case UserRole.nurse:
        user = UserModel(
          id: safeId,
          name: 'Triage Nurse',
          email: cleanEmail,
          role: UserRole.nurse,
          title: 'RPM Nurse',
        );
        break;
      case UserRole.admin:
        user = UserModel(
          id: safeId,
          name: 'Administrator',
          email: cleanEmail,
          role: UserRole.admin,
          title: 'System Admin',
        );
        break;
      case UserRole.clinician:
      case UserRole.healthcare:
        user = UserModel(
          id: safeId,
          name: 'Clinician User',
          email: cleanEmail,
          role: UserRole.clinician,
          title: 'RPM Clinician',
        );
        break;
      default:
        user = UserModel(
          id: safeId,
          name: 'Alex Rivera',
          email: cleanEmail,
          role: UserRole.patient,
          linkedPatientId: 'p_alex',
          title: 'Patient',
        );
    }

    await _storageService.saveCurrentUser(user);
    return user;
  }

  Future<void> logout() async {
    await _storageService.saveCurrentUser(null);
  }
}
