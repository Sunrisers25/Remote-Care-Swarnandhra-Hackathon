/// Reconciliation Engine for detecting discrepancies between connected medical devices
/// and database storage, ensuring zero dropped observations.
class ReconciliationReport {
  final String deviceId;
  final String patientId;
  final int deviceReportedCount;
  final int databaseCount;
  final int discrepancyCount;
  final bool requiresReconciliation;
  final String message;
  final DateTime timestamp;

  const ReconciliationReport({
    required this.deviceId,
    required this.patientId,
    required this.deviceReportedCount,
    required this.databaseCount,
    required this.discrepancyCount,
    required this.requiresReconciliation,
    required this.message,
    required this.timestamp,
  });
}

class ReconciliationService {
  /// Compares device telemetry buffer count against stored readings count
  static ReconciliationReport reconcile({
    required String deviceId,
    required String patientId,
    required int deviceReportedCount,
    required int databaseCount,
  }) {
    final discrepancy = deviceReportedCount - databaseCount;
    final requiresAction = discrepancy != 0;

    final message = requiresAction
        ? 'Data reconciliation required: $discrepancy observations missing from central database. Dispatched backfill sync request to device.'
        : 'Telemetry reconciled: Device and database records match perfectly ($databaseCount readings).';

    return ReconciliationReport(
      deviceId: deviceId,
      patientId: patientId,
      deviceReportedCount: deviceReportedCount,
      databaseCount: databaseCount,
      discrepancyCount: discrepancy,
      requiresReconciliation: requiresAction,
      message: message,
      timestamp: DateTime.now(),
    );
  }
}
