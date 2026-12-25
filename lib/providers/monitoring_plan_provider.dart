import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/monitoring_plan_model.dart';
import '../repositories/monitoring_plan_repository.dart';

class MonitoringPlanProvider extends ChangeNotifier {
  final MonitoringPlanRepository _repository;
  static const _uuid = Uuid();

  List<MonitoringPlanModel> _plans = [];
  bool _isLoading = false;

  MonitoringPlanProvider(this._repository) {
    loadPlans();
  }

  List<MonitoringPlanModel> get allPlans => _plans;
  bool get isLoading => _isLoading;

  void loadPlans() {
    _isLoading = true;
    notifyListeners();
    _plans = _repository.getAllPlans();
    _isLoading = false;
    notifyListeners();
  }

  MonitoringPlanModel? getPlanForPatient(String patientId) {
    return _repository.getPlanForPatient(patientId);
  }

  Future<void> createPlan({
    required String patientId,
    required String patientName,
    required String programName,
    required String description,
    required List<String> metrics,
    required String frequency,
    required Map<String, MetricThreshold> thresholds,
    required List<String> alertRules,
    required String assignedClinician,
  }) async {
    _isLoading = true;
    notifyListeners();

    final now = DateTime.now();
    final plan = MonitoringPlanModel(
      id: _uuid.v4(),
      patientId: patientId,
      patientName: patientName,
      programName: programName,
      description: description,
      metrics: metrics,
      frequency: frequency,
      thresholds: thresholds,
      alertRules: alertRules,
      assignedClinician: assignedClinician,
      startDate: now,
      reviewDate: now.add(const Duration(days: 90)),
      createdAt: now,
      updatedAt: now,
    );

    await _repository.savePlan(plan);
    loadPlans();
  }

  Future<void> updatePlan(MonitoringPlanModel plan) async {
    await _repository.savePlan(plan);
    loadPlans();
  }

  Future<void> updateThreshold({
    required String planId,
    required String metricName,
    required MetricThreshold threshold,
  }) async {
    await _repository.updateThreshold(
      planId: planId,
      metricName: metricName,
      threshold: threshold,
    );
    loadPlans();
  }

  Future<void> togglePlanStatus(String planId) async {
    await _repository.togglePlanStatus(planId);
    loadPlans();
  }
}
