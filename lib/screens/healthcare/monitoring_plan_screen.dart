import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/monitoring_plan_model.dart';
import '../../models/patient_history_event_model.dart';
import '../../models/patient_model.dart';
import '../../providers/communication_provider.dart';
import '../../providers/monitoring_plan_provider.dart';

class MonitoringPlanScreen extends StatefulWidget {
  final PatientModel patient;

  const MonitoringPlanScreen({super.key, required this.patient});

  @override
  State<MonitoringPlanScreen> createState() => _MonitoringPlanScreenState();
}

class _MonitoringPlanScreenState extends State<MonitoringPlanScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _programNameController;
  late TextEditingController _frequencyController;
  late TextEditingController _sysUpperController;
  late TextEditingController _sysLowerController;
  late TextEditingController _diaUpperController;
  late TextEditingController _diaLowerController;
  late TextEditingController _maxJumpController;
  late TextEditingController _hrUpperController;
  late TextEditingController _hrLowerController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final plan = Provider.of<MonitoringPlanProvider>(context, listen: false)
        .getPlanForPatient(widget.patient.id);

    final bp = plan?.thresholds['Blood Pressure'];
    final hr = plan?.thresholds['Heart Rate'];

    _programNameController = TextEditingController(
      text: plan?.programName ?? widget.patient.monitoringProgram,
    );
    _frequencyController = TextEditingController(
      text: plan?.frequency ?? 'Twice Daily (Morning & Evening)',
    );
    _sysUpperController = TextEditingController(
      text: (bp?.upperLimit ?? 140).round().toString(),
    );
    _sysLowerController = TextEditingController(
      text: (bp?.lowerLimit ?? 95).round().toString(),
    );
    _diaUpperController = TextEditingController(
      text: (bp?.secondaryUpperLimit ?? 90).round().toString(),
    );
    _diaLowerController = TextEditingController(
      text: (bp?.secondaryLowerLimit ?? 60).round().toString(),
    );
    _maxJumpController = TextEditingController(
      text: (bp?.maxDeltaJump ?? 20).round().toString(),
    );
    _hrUpperController = TextEditingController(
      text: (hr?.upperLimit ?? 100).round().toString(),
    );
    _hrLowerController = TextEditingController(
      text: (hr?.lowerLimit ?? 55).round().toString(),
    );
  }

  @override
  void dispose() {
    _programNameController.dispose();
    _frequencyController.dispose();
    _sysUpperController.dispose();
    _sysLowerController.dispose();
    _diaUpperController.dispose();
    _diaLowerController.dispose();
    _maxJumpController.dispose();
    _hrUpperController.dispose();
    _hrLowerController.dispose();
    super.dispose();
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final planProvider =
          Provider.of<MonitoringPlanProvider>(context, listen: false);
      final commProvider =
          Provider.of<CommunicationProvider>(context, listen: false);

      final existingPlan = planProvider.getPlanForPatient(widget.patient.id);

      final updatedThresholds = {
        'Blood Pressure': MetricThreshold(
          metricName: 'Blood Pressure',
          lowerLimit: double.tryParse(_sysLowerController.text) ?? 95,
          upperLimit: double.tryParse(_sysUpperController.text) ?? 140,
          secondaryLowerLimit: double.tryParse(_diaLowerController.text) ?? 60,
          secondaryUpperLimit: double.tryParse(_diaUpperController.text) ?? 90,
          maxDeltaJump: double.tryParse(_maxJumpController.text) ?? 20,
          unit: 'mmHg',
        ),
        'Heart Rate': MetricThreshold(
          metricName: 'Heart Rate',
          lowerLimit: double.tryParse(_hrLowerController.text) ?? 55,
          upperLimit: double.tryParse(_hrUpperController.text) ?? 100,
          unit: 'BPM',
        ),
      };

      if (existingPlan != null) {
        final updatedPlan = existingPlan.copyWith(
          programName: _programNameController.text.trim(),
          frequency: _frequencyController.text.trim(),
          thresholds: updatedThresholds,
          updatedAt: DateTime.now(),
        );
        await planProvider.updatePlan(updatedPlan);
      } else {
        await planProvider.createPlan(
          patientId: widget.patient.id,
          patientName: widget.patient.name,
          programName: _programNameController.text.trim(),
          description: 'Personalized thresholds for ${widget.patient.name}',
          metrics: ['Blood Pressure', 'Heart Rate'],
          frequency: _frequencyController.text.trim(),
          thresholds: updatedThresholds,
          alertRules: [
            'Alert if Systolic >= ${_sysUpperController.text} mmHg or Diastolic >= ${_diaUpperController.text} mmHg',
            'Alert if Systolic jump >= ${_maxJumpController.text} mmHg',
          ],
          assignedClinician: widget.patient.assignedClinician,
        );
      }

      await commProvider.logHistoryEvent(
        patientId: widget.patient.id,
        title: 'Monitoring Plan Updated',
        description:
            'Adjusted BP limits to ${_sysUpperController.text}/${_diaUpperController.text} mmHg (Jump limit: ${_maxJumpController.text} mmHg).',
        type: HistoryEventType.planModified,
        actorName: 'Clinical Care Team',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Personalized care plan updated successfully!'),
          backgroundColor: AppColors.success,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update plan: $e'),
          backgroundColor: AppColors.criticalAlert,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = Provider.of<MonitoringPlanProvider>(context)
        .getPlanForPatient(widget.patient.id);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('${widget.patient.name} - Care Plan'),
        actions: [
          if (plan != null)
            IconButton(
              icon: Icon(
                plan.status == PlanStatus.active
                    ? Icons.pause_circle_outline_rounded
                    : Icons.play_circle_outline_rounded,
                color: plan.status == PlanStatus.active
                    ? Colors.amber.shade800
                    : AppColors.success,
                size: 26,
              ),
              tooltip: plan.status == PlanStatus.active
                  ? 'Pause Monitoring Plan'
                  : 'Activate Monitoring Plan',
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                final planProv = Provider.of<MonitoringPlanProvider>(context, listen: false);
                await planProv.togglePlanStatus(plan.id);
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Plan status changed to: ${plan.status == PlanStatus.active ? "Paused" : "Active"}',
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // Plan Status Telemetry Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: plan?.status == PlanStatus.paused
                      ? Colors.amber.shade300
                      : const Color(0xFFE2E8F0),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: plan?.status == PlanStatus.paused
                          ? Colors.amber.shade50
                          : const Color(0xFFF0FDF4),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      plan?.status == PlanStatus.paused
                          ? Icons.pause_circle_rounded
                          : Icons.verified_user_rounded,
                      color: plan?.status == PlanStatus.paused
                          ? Colors.amber.shade800
                          : AppColors.success,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'CARE PLAN STATUS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.8,
                                color: Color(0xFF64748B),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: plan?.status == PlanStatus.paused
                                    ? Colors.amber.shade100
                                    : const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                plan?.status.displayName.toUpperCase() ?? 'ACTIVE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: plan?.status == PlanStatus.paused
                                      ? Colors.amber.shade900
                                      : const Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Supervising Clinician: ${widget.patient.assignedClinician}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Plan Info
            _buildSectionHeader('PROGRAM & PROTOCOL'),
            const SizedBox(height: 12),
            _buildLabeledInputField(
              label: 'RPM Program Name',
              controller: _programNameController,
              icon: Icons.assignment_outlined,
            ),
            const SizedBox(height: 12),
            _buildLabeledInputField(
              label: 'Monitoring Protocol / Frequency',
              controller: _frequencyController,
              icon: Icons.schedule_rounded,
            ),
            const SizedBox(height: 24),

            // Blood Pressure Thresholds
            _buildSectionHeader('BLOOD PRESSURE SAFETY LIMITS'),
            const SizedBox(height: 4),
            const Text(
              'Readings breaching these limits trigger immediate high-priority clinical review.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),

            // Systolic & Diastolic Upper Ceilings
            Row(
              children: [
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'SYSTOLIC CEILING',
                    subtitle: 'High alert threshold',
                    controller: _sysUpperController,
                    unit: 'mmHg',
                    isDanger: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'DIASTOLIC CEILING',
                    subtitle: 'High alert threshold',
                    controller: _diaUpperController,
                    unit: 'mmHg',
                    isDanger: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Systolic & Diastolic Floor Limits
            Row(
              children: [
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'SYSTOLIC FLOOR',
                    subtitle: 'Hypotension floor',
                    controller: _sysLowerController,
                    unit: 'mmHg',
                    isDanger: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'DIASTOLIC FLOOR',
                    subtitle: 'Hypotension floor',
                    controller: _diaLowerController,
                    unit: 'mmHg',
                    isDanger: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Max Allowable Delta Jump
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'MAX CONSECUTIVE SYSTOLIC JUMP',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                                color: Color(0xFF475569),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Flags acute spikes between consecutive readings',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 90,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFCBD5E1)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _maxJumpController,
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                  ),
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  validator: (v) =>
                                      v == null || v.isEmpty ? 'Req' : null,
                                ),
                              ),
                              const Text(
                                ' mmHg',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Resting Heart Rate Limits
            _buildSectionHeader('RESTING HEART RATE LIMITS'),
            const SizedBox(height: 4),
            const Text(
              'Custom beats-per-minute trigger points for bradycardia and tachycardia.',
              style: TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'BRADYCARDIA FLOOR',
                    subtitle: 'Low pulse trigger',
                    controller: _hrLowerController,
                    unit: 'BPM',
                    isDanger: false,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricInputCard(
                    title: 'TACHYCARDIA CEILING',
                    subtitle: 'High pulse trigger',
                    controller: _hrUpperController,
                    unit: 'BPM',
                    isDanger: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Save Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _isSaving ? null : _savePlan,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded, size: 20),
                label: Text(
                  _isSaving
                      ? 'Saving Thresholds...'
                      : 'Save & Apply Monitoring Limits',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.0,
        color: Color(0xFF475569),
      ),
    );
  }

  Widget _buildLabeledInputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(icon, size: 20, color: const Color(0xFF475569)),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Field cannot be empty' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricInputCard({
    required String title,
    required String subtitle,
    required TextEditingController controller,
    required String unit,
    required bool isDanger,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFF475569),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: isDanger
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF3B82F6),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Required' : null,
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

