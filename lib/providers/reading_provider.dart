import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_strings.dart';
import '../core/engine/monitoring_engine.dart';
import '../models/health_reading_model.dart';
import '../models/monitoring_plan_model.dart';
import '../models/monitoring_signal_model.dart';
import '../repositories/patient_repository.dart';
import '../repositories/reading_repository.dart';

class ReadingProvider extends ChangeNotifier {
  final ReadingRepository _readingRepository;
  final PatientRepository _patientRepository;
  static const _uuid = Uuid();

  List<MonitoringSignalModel> _signals = [];
  bool _isLoading = false;

  ReadingProvider(this._readingRepository, this._patientRepository) {
    loadSignals();
  }

  List<MonitoringSignalModel> get allSignals => _signals;
  bool get isLoading => _isLoading;
  List<MonitoringSignalModel> get unreviewedSignals =>
      _signals.where((s) => !s.isReviewed).toList();
  int get recentSignalsCount => unreviewedSignals.length;

  void loadSignals() {
    _signals = _readingRepository.getAllSignals();
    notifyListeners();
  }

  List<HealthReadingModel> getReadingsForPatient(String patientId) {
    return _readingRepository.getReadingsForPatient(patientId);
  }

  HealthReadingModel? getLatestReading(String patientId) {
    return _readingRepository.getLatestReadingForPatient(patientId);
  }

  List<MonitoringSignalModel> getSignalsForPatient(String patientId) {
    return _readingRepository.getSignalsForPatient(patientId);
  }

  /// Submits and evaluates a new reading through the clinical monitoring engine
  Future<MonitoringEvaluationResult> submitReading({
    required String patientId,
    required String patientName,
    double? systolic,
    double? diastolic,
    double? heartRate,
    double? oxygenSaturation,
    double? bloodGlucose,
    double? temperature,
    double? weight,
    List<String> symptoms = const [],
    String? medicationAdherence,
    String? notes,
    DateTime? timestamp,
    String? deviceId,
    String source = 'Manual Entry',
    MonitoringPlanModel? plan,
  }) async {
    _isLoading = true;
    notifyListeners();

    final previousReading =
        _readingRepository.getLatestReadingForPatient(patientId);

    // Initial reading object to pass through evaluation engine
    final tempReading = HealthReadingModel(
      id: _uuid.v4(),
      patientId: patientId,
      timestamp: timestamp ?? DateTime.now(),
      systolic: systolic,
      diastolic: diastolic,
      heartRate: heartRate,
      oxygenSaturation: oxygenSaturation,
      bloodGlucose: bloodGlucose,
      temperature: temperature,
      weight: weight,
      symptoms: symptoms,
      medicationAdherence: medicationAdherence,
      notes: notes,
      status: MonitoringStatus.normal,
      deviceId: deviceId,
      source: source,
    );

    // Evaluate using plan if provided, or clinical engine
    MonitoringEvaluationResult primaryResult;
    if (plan != null) {
      primaryResult = MonitoringEngine.evaluateWithPlan(
        reading: tempReading,
        previousReading: previousReading,
        plan: plan,
      );
    } else {
      // Standard multi-metric evaluation
      final evaluations = <MonitoringEvaluationResult>[];

      if (systolic != null && diastolic != null) {
        evaluations.add(
          MonitoringEngine.evaluateBloodPressure(
            systolic: systolic,
            diastolic: diastolic,
            previousSystolic: previousReading?.systolic,
            previousDiastolic: previousReading?.diastolic,
          ),
        );
      }

      if (bloodGlucose != null) {
        evaluations.add(
          MonitoringEngine.evaluateBloodGlucose(
            glucose: bloodGlucose,
            previousGlucose: previousReading?.bloodGlucose,
          ),
        );
      }

      if (heartRate != null) {
        evaluations.add(
          MonitoringEngine.evaluateHeartRate(
            hr: heartRate,
            previousHr: previousReading?.heartRate,
          ),
        );
      }

      if (oxygenSaturation != null) {
        evaluations.add(
          MonitoringEngine.evaluateOxygenSaturation(
            spo2: oxygenSaturation,
            previousSpo2: previousReading?.oxygenSaturation,
          ),
        );
      }

      if (temperature != null) {
        evaluations.add(
          MonitoringEngine.evaluateTemperature(
            temp: temperature,
            previousTemp: previousReading?.temperature,
          ),
        );
      }

      if (weight != null) {
        evaluations.add(
          MonitoringEngine.evaluateWeight(
            weight: weight,
            previousWeight: previousReading?.weight,
          ),
        );
      }

      if (evaluations.any((e) => e.status == MonitoringStatus.requiresReview)) {
        primaryResult = evaluations
            .firstWhere((e) => e.status == MonitoringStatus.requiresReview);
      } else if (evaluations
          .any((e) => e.status == MonitoringStatus.attention)) {
        primaryResult = evaluations
            .firstWhere((e) => e.status == MonitoringStatus.attention);
      } else if (evaluations.isNotEmpty) {
        primaryResult = evaluations.first;
      } else {
        primaryResult = MonitoringEvaluationResult.normal();
      }
    }

    // Build final reading model
    final reading = HealthReadingModel(
      id: tempReading.id,
      patientId: patientId,
      timestamp: tempReading.timestamp,
      systolic: systolic,
      diastolic: diastolic,
      heartRate: heartRate,
      oxygenSaturation: oxygenSaturation,
      bloodGlucose: bloodGlucose,
      temperature: temperature,
      weight: weight,
      symptoms: symptoms,
      medicationAdherence: medicationAdherence,
      notes: notes,
      status: primaryResult.status,
      signalTitle: primaryResult.status != MonitoringStatus.normal
          ? primaryResult.title
          : null,
      signalMessage: primaryResult.status != MonitoringStatus.normal
          ? primaryResult.message
          : null,
      deltaSummary: primaryResult.deltaSummary,
      deviceId: deviceId,
      source: source,
    );

    // Save reading
    await _readingRepository.addReading(reading);

    // If concerning or meaningful change detected, generate an operational signal
    if (primaryResult.status == MonitoringStatus.requiresReview ||
        primaryResult.isMeaningfulChange) {
      final isCrit = primaryResult.status == MonitoringStatus.requiresReview;
      final signal = MonitoringSignalModel(
        id: _uuid.v4(),
        patientId: patientId,
        patientName: patientName,
        metricName: primaryResult.metricName ?? 'Vitals Reading',
        currentValue: primaryResult.currentValue ?? reading.summaryText,
        previousValue: primaryResult.previousValue,
        deltaSummary: primaryResult.deltaSummary,
        status: primaryResult.status,
        alertState: AlertState.newAlert,
        priority: isCrit ? AlertPriority.urgent : AlertPriority.medium,
        message: primaryResult.message,
        guidance: AppStrings.concerningSignalGuidance,
        createdAt: DateTime.now(),
        isReviewed: false,
      );

      await _readingRepository.addSignal(signal);
      loadSignals();
    }

    // Update patient roster status
    await _patientRepository.updatePatientStatus(
      patientId: patientId,
      newStatus: primaryResult.status,
      latestSummary: reading.summaryText,
    );

    _isLoading = false;
    notifyListeners();
    return primaryResult;
  }

  Future<void> markSignalReviewed({
    required String signalId,
    required String reviewerName,
  }) async {
    await _readingRepository.markSignalReviewed(
      signalId: signalId,
      reviewerName: reviewerName,
    );
    loadSignals();
  }

  Future<void> updateSignalState({
    required String signalId,
    required AlertState state,
    required String reviewerName,
  }) async {
    await _readingRepository.updateSignalState(
      signalId: signalId,
      state: state,
      reviewerName: reviewerName,
    );
    loadSignals();
  }
}
