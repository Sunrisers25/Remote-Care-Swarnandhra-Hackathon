import '../core/engine/monitoring_engine.dart';
import '../models/patient_model.dart';
import '../services/storage_service.dart';

class PatientRepository {
  final StorageService _storage;

  PatientRepository(this._storage);

  List<PatientModel> getAllPatients() {
    return _storage.getPatients();
  }

  PatientModel? getPatientById(String id) {
    final list = _storage.getPatients();
    try {
      return list.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addPatient(PatientModel patient) async {
    final list = _storage.getPatients();
    list.insert(0, patient);
    await _storage.savePatients(list);
  }

  Future<void> updatePatient(PatientModel patient) async {
    final list = _storage.getPatients();
    final index = list.indexWhere((p) => p.id == patient.id);
    if (index != -1) {
      list[index] = patient;
      await _storage.savePatients(list);
    }
  }

  Future<void> updatePatientStatus({
    required String patientId,
    required MonitoringStatus newStatus,
    required String latestSummary,
  }) async {
    final list = _storage.getPatients();
    final index = list.indexWhere((p) => p.id == patientId);
    if (index != -1) {
      final existing = list[index];
      list[index] = existing.copyWith(
        status: newStatus,
        latestReadingSummary: latestSummary,
        lastUpdated: DateTime.now(),
      );
      await _storage.savePatients(list);
    }
  }

  List<PatientModel> getMissingReadingsPatients() {
    final all = _storage.getPatients();
    return all.where((p) => p.isReadingMissing).toList();
  }

  List<PatientModel> searchPatients({
    String query = '',
    MonitoringStatus? statusFilter,
    String? programFilter,
  }) {
    final all = _storage.getPatients();
    return all.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query.toLowerCase()) ||
          p.primaryCondition.toLowerCase().contains(query.toLowerCase()) ||
          (p.caregiverName?.toLowerCase().contains(query.toLowerCase()) ?? false);

      final matchesStatus = statusFilter == null || p.status == statusFilter;
      final matchesProgram = programFilter == null ||
          programFilter.isEmpty ||
          p.monitoringProgram.toLowerCase() == programFilter.toLowerCase();

      return matchesQuery && matchesStatus && matchesProgram;
    }).toList();
  }
}
