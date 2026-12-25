import '../models/health_reading_model.dart';
import '../models/monitoring_signal_model.dart';
import '../services/storage_service.dart';

class ReadingRepository {
  final StorageService _storage;

  ReadingRepository(this._storage);

  List<HealthReadingModel> getReadingsForPatient(String patientId) {
    final all = _storage.getReadings();
    final patientReadings = all.where((r) => r.patientId == patientId).toList();
    patientReadings.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return patientReadings;
  }

  HealthReadingModel? getLatestReadingForPatient(String patientId) {
    final list = getReadingsForPatient(patientId);
    return list.isNotEmpty ? list.first : null;
  }

  HealthReadingModel? getPreviousReadingForPatient(String patientId) {
    final list = getReadingsForPatient(patientId);
    return list.length > 1 ? list[1] : null;
  }

  Future<void> addReading(HealthReadingModel reading) async {
    final all = _storage.getReadings();
    all.insert(0, reading);
    await _storage.saveReadings(all);
  }

  List<MonitoringSignalModel> getAllSignals() {
    final list = _storage.getSignals();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  List<MonitoringSignalModel> getSignalsForPatient(String patientId) {
    final all = getAllSignals();
    return all.where((s) => s.patientId == patientId).toList();
  }

  Future<void> addSignal(MonitoringSignalModel signal) async {
    final all = _storage.getSignals();
    all.insert(0, signal);
    await _storage.saveSignals(all);
  }

  Future<void> markSignalReviewed({
    required String signalId,
    required String reviewerName,
  }) async {
    await updateSignalState(
      signalId: signalId,
      state: AlertState.resolved,
      reviewerName: reviewerName,
    );
  }

  Future<void> updateSignalState({
    required String signalId,
    required AlertState state,
    required String reviewerName,
  }) async {
    final all = _storage.getSignals();
    final index = all.indexWhere((s) => s.id == signalId);
    if (index != -1) {
      all[index] = all[index].copyWith(
        alertState: state,
        isReviewed: state == AlertState.resolved || state == AlertState.acknowledged,
        reviewedAt: DateTime.now(),
        reviewedBy: reviewerName,
      );
      await _storage.saveSignals(all);
    }
  }
}
