import 'package:flutter/foundation.dart';
import '../core/engine/monitoring_engine.dart';
import '../models/patient_model.dart';
import '../repositories/patient_repository.dart';

class PatientProvider extends ChangeNotifier {
  final PatientRepository _repository;

  List<PatientModel> _patients = [];
  PatientModel? _selectedPatient;
  String _searchQuery = '';
  MonitoringStatus? _statusFilter;
  String? _programFilter;
  bool _isLoading = false;

  PatientProvider(this._repository) {
    loadPatients();
  }

  List<PatientModel> get allPatients => _patients;
  PatientModel? get selectedPatient => _selectedPatient;
  String get searchQuery => _searchQuery;
  MonitoringStatus? get statusFilter => _statusFilter;
  String? get programFilter => _programFilter;
  bool get isLoading => _isLoading;

  List<PatientModel> get filteredPatients {
    return _repository.searchPatients(
      query: _searchQuery,
      statusFilter: _statusFilter,
      programFilter: _programFilter,
    );
  }

  // Dashboard Summary Metrics
  int get totalMonitoredCount => _patients.length;
  int get needsReviewCount =>
      _patients.where((p) => p.status == MonitoringStatus.requiresReview).length;
  int get attentionCount =>
      _patients.where((p) => p.status == MonitoringStatus.attention).length;
  int get normalCount =>
      _patients.where((p) => p.status == MonitoringStatus.normal).length;
  int get missingReadingsCount =>
      _patients.where((p) => p.isReadingMissing).length;

  List<PatientModel> get patientsRequiringAttention => _patients
      .where((p) =>
          p.status == MonitoringStatus.requiresReview ||
          p.status == MonitoringStatus.attention)
      .toList();

  List<PatientModel> get missingReadingsPatients =>
      _patients.where((p) => p.isReadingMissing).toList();

  void loadPatients() {
    _isLoading = true;
    notifyListeners();
    _patients = _repository.getAllPatients();
    _isLoading = false;
    notifyListeners();
  }

  void selectPatient(String patientId) {
    _selectedPatient = _repository.getPatientById(patientId);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(MonitoringStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setProgramFilter(String? program) {
    _programFilter = program;
    notifyListeners();
  }

  Future<void> enrollPatient(PatientModel newPatient) async {
    _isLoading = true;
    notifyListeners();
    await _repository.addPatient(newPatient);
    loadPatients();
    _selectedPatient = newPatient;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updatePatient(PatientModel patient) async {
    await _repository.updatePatient(patient);
    loadPatients();
    if (_selectedPatient?.id == patient.id) {
      _selectedPatient = patient;
    }
    notifyListeners();
  }

  void refresh() {
    loadPatients();
    if (_selectedPatient != null) {
      _selectedPatient = _repository.getPatientById(_selectedPatient!.id);
    }
    notifyListeners();
  }
}
