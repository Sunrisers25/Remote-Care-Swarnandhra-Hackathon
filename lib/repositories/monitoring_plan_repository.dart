import '../models/monitoring_plan_model.dart';
import '../services/storage_service.dart';

class MonitoringPlanRepository {
  final StorageService _storage;

  MonitoringPlanRepository(this._storage);

  List<MonitoringPlanModel> getAllPlans() {
    return _storage.getPlans();
  }

  MonitoringPlanModel? getPlanById(String planId) {
    final list = _storage.getPlans();
    try {
      return list.firstWhere((p) => p.id == planId);
    } catch (_) {
      return null;
    }
  }

  MonitoringPlanModel? getPlanForPatient(String patientId) {
    final list = _storage.getPlans();
    try {
      return list.firstWhere((p) => p.patientId == patientId);
    } catch (_) {
      return null;
    }
  }

  Future<void> savePlan(MonitoringPlanModel plan) async {
    final list = _storage.getPlans();
    final index = list.indexWhere((p) => p.id == plan.id);
    if (index != -1) {
      list[index] = plan;
    } else {
      list.insert(0, plan);
    }
    await _storage.savePlans(list);
  }

  Future<void> updateThreshold({
    required String planId,
    required String metricName,
    required MetricThreshold threshold,
  }) async {
    final plan = getPlanById(planId);
    if (plan != null) {
      final updatedThresholds = Map<String, MetricThreshold>.from(plan.thresholds);
      updatedThresholds[metricName] = threshold;
      final updatedPlan = plan.copyWith(
        thresholds: updatedThresholds,
        updatedAt: DateTime.now(),
      );
      await savePlan(updatedPlan);
    }
  }

  Future<void> togglePlanStatus(String planId) async {
    final plan = getPlanById(planId);
    if (plan != null) {
      final newStatus = plan.status == PlanStatus.active ? PlanStatus.paused : PlanStatus.active;
      await savePlan(plan.copyWith(status: newStatus, updatedAt: DateTime.now()));
    }
  }
}
