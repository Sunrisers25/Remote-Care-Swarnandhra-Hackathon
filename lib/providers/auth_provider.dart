import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authService) {
    _currentUser = _authService.currentUser;
  }

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  UserRole? get currentRole => _currentUser?.role;
  bool get isPatient => _currentUser?.role == UserRole.patient;
  bool get isHealthcare =>
      _currentUser?.role == UserRole.healthcare ||
      _currentUser?.role == UserRole.clinician;
  bool get isCaregiver => _currentUser?.role == UserRole.caregiver;
  bool get isNurse => _currentUser?.role == UserRole.nurse;
  bool get isAdmin => _currentUser?.role == UserRole.admin;
  bool get isClinician =>
      _currentUser?.role == UserRole.clinician ||
      _currentUser?.role == UserRole.healthcare;
  bool get isClinicalStaff => _currentUser?.isClinicalStaff ?? false;

  Future<bool> login({
    required String email,
    required String password,
    UserRole? requestedRole,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentUser = await _authService.login(
        email: email,
        password: password,
        requestedRole: requestedRole,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    await _authService.logout();
    _currentUser = null;
    _isLoading = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
