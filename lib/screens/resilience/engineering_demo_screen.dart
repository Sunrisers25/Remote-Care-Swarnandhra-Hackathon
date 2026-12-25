import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/resilience/circuit_breaker.dart';
import '../../core/resilience/idempotency_manager.dart';
import '../../core/resilience/reconciliation_service.dart';
import '../../core/resilience/retry_queue.dart';
import '../../providers/auth_provider.dart';
import '../auth/role_selection_screen.dart';

class EngineeringDemoScreen extends StatefulWidget {
  const EngineeringDemoScreen({super.key});

  @override
  State<EngineeringDemoScreen> createState() => _EngineeringDemoScreenState();
}

class _EngineeringDemoScreenState extends State<EngineeringDemoScreen> {
  // 1. Circuit Breaker demo instance
  final CircuitBreaker _cellularGatewayBreaker = CircuitBreaker(
    name: 'CellularGatewayService',
    failureThreshold: 2,
    resetTimeout: const Duration(seconds: 5),
  );

  // Simulation Logs
  final List<String> _simLogs = [];

  // Idempotency demo state
  int _idempotencySubmissionCount = 0;
  String _idempotencyOutcome = 'Ready to test idempotency';

  // Replay Attack demo state
  String _replayOutcome = 'Ready to test nonce validation';

  // Notification Queue demo state
  QueuedTask? _currentQueuedTask;
  String _queueOutcome = 'Ready to test delivery retry';

  // Reconciliation demo state
  ReconciliationReport? _reconciliationReport;

  void _log(String message) {
    setState(() {
      _simLogs.insert(0, '[${DateTime.now().toIso8601String().substring(11, 19)}] $message');
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    Future<void> handleLogout() async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
              SizedBox(width: 8),
              Text('Confirm Logout', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: const Text(
            'Are you sure you want to end your Engineering & DevOps session?',
            style: TextStyle(fontSize: 14, color: Color(0xFF475569)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF4444),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Logout', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await auth.logout();
        if (!context.mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const RoleSelectionScreen()),
          (route) => false,
        );
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Engineering Resilience Console',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Clear Logs',
            onPressed: () => setState(() => _simLogs.clear()),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444)),
            tooltip: 'Logout / Switch Role',
            onPressed: handleLogout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Regulatory / Engineering Notice
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: Color(0xFF2563EB), size: 22),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Live simulation of failure recovery, idempotency, circuit breaking, and telemetry reconciliation.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E40AF),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Demo 1: Circuit Breaker
            _buildDemoCard(
              title: '1. Cellular Gateway Circuit Breaker',
              subtitle: 'Protects against cascading failures during external carrier outages.',
              badgeText: _cellularGatewayBreaker.state.name.toUpperCase(),
              badgeColor: _cellularGatewayBreaker.isClosed
                  ? Colors.green
                  : (_cellularGatewayBreaker.isOpen ? Colors.red : Colors.orange),
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Consecutive Failures: ${_cellularGatewayBreaker.consecutiveFailures} / ${_cellularGatewayBreaker.failureThreshold}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.flash_off_rounded, size: 16),
                        label: const Text('Trip Circuit (Simulate Outage)'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: () {
                          _cellularGatewayBreaker.forceTripOpen();
                          _log('Simulated carrier outage: Circuit state tripped to OPEN.');
                        },
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.send_rounded, size: 16),
                        label: const Text('Execute Request'),
                        onPressed: () async {
                          try {
                            await _cellularGatewayBreaker.execute(
                              () async {
                                _log('Request transmitted successfully through CLOSED circuit.');
                                return 'SUCCESS';
                              },
                              fallback: () async {
                                _log('Fallback activated: Telemetry safely buffered to local SQLite queue.');
                                return 'FALLBACK_BUFFERED';
                              },
                            );
                          } catch (e) {
                            _log('Call rejected: $e');
                          }
                          setState(() {});
                        },
                      ),
                      OutlinedButton(
                        child: const Text('Reset Circuit'),
                        onPressed: () {
                          _cellularGatewayBreaker.forceResetClosed();
                          _log('Circuit manually reset to CLOSED state.');
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Demo 2: Replay Attack Protection
            _buildDemoCard(
              title: '2. Device Replay Attack Protection',
              subtitle: 'Cryptographic nonces & timestamp windows reject replayed telemetry.',
              badgeText: 'SECURITY GUARD',
              badgeColor: Colors.indigo,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_replayOutcome,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                        child: const Text('Send Reading (Nonce: "NONCE-8801")'),
                        onPressed: () {
                          final valid = IdempotencyManager.validateDeviceSecurity(
                            deviceId: 'dev_cuff_01',
                            nonce: 'NONCE-8801',
                            eventTimestamp: DateTime.now(),
                          );
                          setState(() {
                            _replayOutcome = valid
                                ? 'VALID: Nonce "NONCE-8801" authenticated and consumed.'
                                : 'REJECTED: Nonce already used!';
                          });
                          _log(_replayOutcome);
                        },
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                        child: const Text('Replay Same Telemetry ("NONCE-8801")'),
                        onPressed: () {
                          final valid = IdempotencyManager.validateDeviceSecurity(
                            deviceId: 'dev_cuff_01',
                            nonce: 'NONCE-8801',
                            eventTimestamp: DateTime.now(),
                          );
                          setState(() {
                            _replayOutcome = valid
                                ? 'VALID'
                                : 'BLOCKED: Replay attack detected! Nonce "NONCE-8801" rejected.';
                          });
                          _log('SECURITY ALERT: Replay attack prevented on device "dev_cuff_01".');
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Demo 3: Idempotency & Deduplication
            _buildDemoCard(
              title: '3. Duplicate Event Idempotency',
              subtitle: 'Guarantees that resending the same observation never duplicates alerts.',
              badgeText: 'IDEMPOTENT',
              badgeColor: Colors.teal,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_idempotencyOutcome,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.repeat_rounded, size: 16),
                    label: Text(
                      _idempotencySubmissionCount == 0
                          ? 'Send Observation (Idempotency Key: "IDEM-BP-99")'
                          : 'Resend Observation with Same Key (Attempt #${_idempotencySubmissionCount + 1})',
                    ),
                    onPressed: () {
                      _idempotencySubmissionCount++;
                      const key = 'IDEM-BP-99';
                      if (IdempotencyManager.isDuplicate(key)) {
                        final cached = IdempotencyManager.getCachedResult(key);
                        setState(() {
                          _idempotencyOutcome =
                              'DUPLICATE SUPPRESSED: Returning cached outcome ($cached). Zero duplicate alerts created.';
                        });
                        _log('Idempotency Guard: Suppressed duplicate observation for key "$key".');
                      } else {
                        IdempotencyManager.registerKey(key, 'STATUS:NORMAL_BP_120_80');
                        setState(() {
                          _idempotencyOutcome =
                              'FIRST INGESTION: Stored observation and registered idempotency key "$key".';
                        });
                        _log('Ingested new observation with key "$key".');
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Demo 4: Notification Delivery & Dead-Letter Queue
            _buildDemoCard(
              title: '4. Asynchronous Retry Queue & DLQ',
              subtitle: 'Exponential backoff for SMS nudges with Dead-Letter Queue isolation.',
              badgeText: _currentQueuedTask?.status.name.toUpperCase() ?? 'QUEUE READY',
              badgeColor: _currentQueuedTask?.isDeadLetter ?? false
                  ? Colors.red
                  : Colors.purple,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_queueOutcome,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton(
                        child: const Text('Enqueue Failing SMS Task'),
                        onPressed: () {
                          final task = RetryQueue.enqueue(
                            type: 'SMS_NUDGE',
                            payload: {'patient': 'Alex Rivera', 'phone': '+15552345678'},
                            maxRetries: 3,
                          );
                          setState(() {
                            _currentQueuedTask = task;
                            _queueOutcome = 'Enqueued Task ${task.id}. Status: PENDING.';
                          });
                          _log('Enqueued task ${task.id} to retry queue.');
                        },
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber.shade900),
                        onPressed: _currentQueuedTask == null
                            ? null
                            : () async {
                                await RetryQueue.processTask(
                                  _currentQueuedTask!,
                                  (_) async => false, // Simulate failure
                                );
                                setState(() {
                                  _queueOutcome =
                                      'Task ${_currentQueuedTask!.id}: Attempt #${_currentQueuedTask!.attemptCount}, Status: ${_currentQueuedTask!.status.name}.';
                                });
                                _log('Processing task failed. Escalated to ${_currentQueuedTask!.status.name}.');
                              },
                        child: const Text('Simulate Failure & Retry'),
                      ),
                      if (RetryQueue.deadLetterTasks.isNotEmpty)
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                          child: const Text('Re-drive Dead-Letter Task'),
                          onPressed: () {
                            final dlqTask = RetryQueue.deadLetterTasks.first;
                            RetryQueue.redriveDeadLetterTask(dlqTask.id);
                            setState(() {
                              _currentQueuedTask = dlqTask;
                              _queueOutcome = 'Re-driven DLQ task ${dlqTask.id} back to PENDING.';
                            });
                            _log('Re-driven task ${dlqTask.id} from DLQ.');
                          },
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Demo 5: Telemetry Reconciliation
            _buildDemoCard(
              title: '5. Medical Device Data Reconciliation',
              subtitle: 'Identifies discrepancy between device hardware buffer and database.',
              badgeText: _reconciliationReport == null
                  ? 'IDLE'
                  : (_reconciliationReport!.requiresReconciliation ? 'ACTION REQUIRED' : 'RECONCILED'),
              badgeColor: _reconciliationReport?.requiresReconciliation ?? false
                  ? Colors.red
                  : Colors.green,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_reconciliationReport != null)
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: _reconciliationReport!.requiresReconciliation
                            ? Colors.red.shade50
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _reconciliationReport!.message,
                        style: TextStyle(
                          fontSize: 12,
                          color: _reconciliationReport!.requiresReconciliation
                              ? Colors.red.shade900
                              : Colors.green.shade900,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ElevatedButton(
                        child: const Text('Reconcile (Device: 100 vs DB: 98)'),
                        onPressed: () {
                          final report = ReconciliationService.reconcile(
                            deviceId: 'dev_cuff_01',
                            patientId: 'p_alex',
                            deviceReportedCount: 100,
                            databaseCount: 98,
                          );
                          setState(() => _reconciliationReport = report);
                          _log(report.message);
                        },
                      ),
                      OutlinedButton(
                        child: const Text('Backfill Missing (Device: 100 vs DB: 100)'),
                        onPressed: () {
                          final report = ReconciliationService.reconcile(
                            deviceId: 'dev_cuff_01',
                            patientId: 'p_alex',
                            deviceReportedCount: 100,
                            databaseCount: 100,
                          );
                          setState(() => _reconciliationReport = report);
                          _log(report.message);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Live Execution Log Stream
            const Text(
              'Real-Time Resilience Audit Stream',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              height: 160,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _simLogs.isEmpty
                  ? const Center(
                      child: Text(
                        'No simulation events executed yet. Trigger a failure scenario above.',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _simLogs.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            _simLogs[index],
                            style: const TextStyle(
                              color: Color(0xFF38BDF8),
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 24),

            // Logout & Session End Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout_rounded, color: Color(0xFFEF4444), size: 20),
                label: const Text(
                  'Logout / Switch Role',
                  style: TextStyle(
                    color: Color(0xFFEF4444),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.5),
                  backgroundColor: const Color(0xFFFEF2F2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: handleLogout,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoCard({
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required Widget content,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF475569),
              height: 1.35,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: Color(0xFFF1F5F9)),
          ),
          content,
        ],
      ),
    );
  }
}
