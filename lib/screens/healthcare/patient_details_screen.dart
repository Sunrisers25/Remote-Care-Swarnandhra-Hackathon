import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/patient_model.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/health/signal_alert_card.dart';
import '../../widgets/health/trend_line_chart.dart';
import '../../widgets/tasks/task_card_item.dart';
import 'dart:convert';
import '../../core/interoperability/fhir_converter.dart';
import '../../models/follow_up_task_model.dart';
import '../../models/health_reading_model.dart';
import '../communication/messages_screen.dart';
import '../consent/patient_consent_screen.dart';
import '../../services/sms_service.dart';
import 'create_follow_up_screen.dart';
import 'device_management_screen.dart';
import 'monitoring_plan_screen.dart';
import '../../services/share_service.dart';
import 'patient_history_screen.dart';
import 'patient_report_screen.dart';

class PatientDetailsScreen extends StatefulWidget {
  final String patientId;

  const PatientDetailsScreen({super.key, required this.patientId});

  @override
  State<PatientDetailsScreen> createState() => _PatientDetailsScreenState();
}

class _PatientDetailsScreenState extends State<PatientDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final patientProvider = context.watch<PatientProvider>();
    final readingProvider = context.watch<ReadingProvider>();
    final taskProvider = context.watch<TaskProvider>();

    final patient = patientProvider.allPatients.firstWhere(
      (p) => p.id == widget.patientId,
      orElse: () => PatientModel(
        id: widget.patientId,
        name: 'Unknown Patient',
        age: 0,
        gender: 'Unknown',
        primaryCondition: 'N/A',
        status: MonitoringStatus.normal,
        latestReadingSummary: 'N/A',
        lastUpdated: DateTime.now(),
        phone: 'N/A',
        email: 'N/A',
        assignedClinician: 'Dr. Sarah Chen, MD',
      ),
    );

    final readings = readingProvider.getReadingsForPatient(widget.patientId);
    final latestReading = readings.isNotEmpty ? readings.first : null;
    final previousReading = readings.length > 1 ? readings[1] : null;

    final signals = readingProvider.getSignalsForPatient(widget.patientId);
    final tasks = taskProvider.getTasksForPatient(widget.patientId);

    // Prepare trend chart spots for systolic/diastolic or glucose
    final primarySpots = <FlSpot>[];
    final secondarySpots = <FlSpot>[];
    final dateLabels = <String>[];
    final bpReadings =
        readings.where((r) => r.systolic != null).toList().reversed.toList();
    for (int i = 0; i < bpReadings.length; i++) {
      primarySpots.add(FlSpot(i.toDouble(), bpReadings[i].systolic!));
      if (bpReadings[i].diastolic != null) {
        secondarySpots.add(FlSpot(i.toDouble(), bpReadings[i].diastolic!));
      }
      dateLabels.add(DateFormatter.formatShortDate(bpReadings[i].timestamp));
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(patient.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_rounded),
            tooltip: 'Summary Report',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PatientReportScreen(patient: patient),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            tooltip: 'Message Care Team',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MessagesScreen(patient: patient),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_task_rounded),
            tooltip: 'Create Follow-Up',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CreateFollowUpScreen(preselectedPatient: patient),
                ),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: CustomButton(
            text: 'Create Follow-Up Task',
            icon: Icons.add_task_rounded,
            backgroundColor: AppColors.secondary,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CreateFollowUpScreen(preselectedPatient: patient),
                ),
              );
            },
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Demographic Header Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                patient.name,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.4,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                '${patient.age} years old  •  ${patient.gender}  •  ${patient.primaryCondition}',
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              if (patient.caregiverName != null) ...[
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.family_restroom_rounded,
                                          size: 15, color: Color(0xFF2563EB)),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          'Caregiver: ${patient.caregiverName} (${patient.caregiverPhone ?? ""})',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF1E40AF),
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        StatusBadge(status: patient.status),
                      ],
                    ),
                    const Divider(height: 24),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        InkWell(
                          onTap: () {
                            final defaultMsg =
                                'Hello ${patient.name}, this is your RemoteCare clinical team. '
                                'Please review your care plan and submit your latest vitals reading today.';
                            SmsService.promptAndSendSms(
                              context: context,
                              defaultPhone: patient.phone,
                              patientName: patient.name,
                              defaultMessage: defaultMsg,
                            );
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.sms_outlined,
                                    size: 14, color: AppColors.primary),
                                const SizedBox(width: 4),
                                Text(
                                  'SMS ${patient.phone}',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.schedule_rounded,
                                size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              'Updated: ${DateFormatter.formatRelativeTime(patient.lastUpdated)}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Phase 2 Quick Action Hub (Care Plan, Devices, History, Reports, Chat)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildHubButton(
                      label: 'Care Plan',
                      icon: Icons.assignment_outlined,
                      color: Colors.indigo,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                MonitoringPlanScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'RPM Devices',
                      icon: Icons.devices_rounded,
                      color: Colors.teal,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                DeviceManagementScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'Timeline Log',
                      icon: Icons.history_rounded,
                      color: Colors.deepPurple,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PatientHistoryScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'Summary Report',
                      icon: Icons.picture_as_pdf_rounded,
                      color: Colors.red.shade700,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                PatientReportScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'Patient Chat',
                      icon: Icons.chat_rounded,
                      color: AppColors.primary,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MessagesScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'Privacy & Consent',
                      icon: Icons.privacy_tip_outlined,
                      color: Colors.teal.shade800,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PatientConsentScreen(
                              patientId: patient.id,
                              patientName: patient.name,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildHubButton(
                      label: 'Export FHIR R4',
                      icon: Icons.code_rounded,
                      color: Colors.blueGrey.shade800,
                      onTap: () {
                        _showFhirExportDialog(context, patient, readings, tasks);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Latest vs Previous Comparison
              const Text(
                'Readings Comparison',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: patient.status == MonitoringStatus.requiresReview
                        ? AppColors.statusConcerning.withOpacity(0.5)
                        : const Color(0xFFE2E8F0),
                    width: patient.status == MonitoringStatus.requiresReview ? 1.5 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Column Timestamps Header
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF0F172A),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'LATEST READING',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF475569),
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                latestReading != null
                                    ? DateFormatter.formatDateTime(latestReading.timestamp)
                                    : 'No data',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (previousReading != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF94A3B8),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      'PREVIOUS READING',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF64748B),
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  DateFormatter.formatDateTime(previousReading.timestamp),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),

                    // Primary Biometric Comparison Row: Blood Pressure
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Blood Pressure',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                latestReading != null && latestReading.systolic != null
                                    ? '${latestReading.systolic!.round()}/${latestReading.diastolic?.round() ?? "--"} mmHg'
                                    : '--',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: patient.status == MonitoringStatus.requiresReview
                                      ? AppColors.statusConcerning
                                      : const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (previousReading != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Blood Pressure',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  previousReading.systolic != null
                                      ? '${previousReading.systolic!.round()}/${previousReading.diastolic?.round() ?? "--"} mmHg'
                                      : '--',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Secondary Biometric Comparison Row: Heart Rate
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Heart Rate',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                latestReading?.heartRate != null
                                    ? '${latestReading!.heartRate!.round()} BPM'
                                    : '--',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (previousReading != null) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Heart Rate',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  previousReading.heartRate != null
                                      ? '${previousReading.heartRate!.round()} BPM'
                                      : '--',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),

                    // Additional Vitals Pill (if present in previous/latest)
                    if (previousReading?.bloodGlucose != null || previousReading?.oxygenSaturation != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          'Other baseline metrics: '
                          '${previousReading?.bloodGlucose != null ? "Glucose ${previousReading!.bloodGlucose!.round()} mg/dL • " : ""}'
                          '${previousReading?.oxygenSaturation != null ? "SpO2 ${previousReading!.oxygenSaturation!.round()}% • " : ""}'
                          '${previousReading?.weight != null ? "Weight ${previousReading!.weight!} kg" : ""}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],

                    // Delta Indicator Banner
                    if (latestReading?.deltaSummary != null) ...[
                      const SizedBox(height: 12),
                      Builder(builder: (context) {
                        final delta = latestReading!.deltaSummary!;
                        final isConcerning = patient.status == MonitoringStatus.requiresReview;
                        final isImprovement = delta.contains('-') &&
                            !delta.contains('hr') &&
                            !isConcerning;

                        final bgColor = isConcerning
                            ? AppColors.statusConcerningBg
                            : (isImprovement ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9));
                        final textColor = isConcerning
                            ? AppColors.statusConcerningText
                            : (isImprovement ? const Color(0xFF047857) : const Color(0xFF334155));
                        final icon = isConcerning
                            ? Icons.warning_amber_rounded
                            : (isImprovement ? Icons.check_circle_outline_rounded : Icons.info_outline_rounded);

                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isConcerning
                                  ? AppColors.statusConcerning.withOpacity(0.3)
                                  : (isImprovement ? const Color(0xFFA7F3D0) : const Color(0xFFCBD5E1)),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(icon, size: 16, color: textColor),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  isConcerning
                                      ? 'Review trigger: $delta'
                                      : 'Change vs previous: $delta (Within normal limit)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: textColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Active Monitoring Signals Section
              if (signals.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Monitoring Signals',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.statusConcerningBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${signals.length} Detected',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: AppColors.statusConcerningText,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...signals.map((signal) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SignalAlertCard(
                        signal: signal,
                        showPatientName: false,
                        onReviewPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CreateFollowUpScreen(
                                preselectedPatient: patient,
                                initialNotes:
                                    'Follow up regarding ${signal.metricName} shift (${signal.currentValue}).',
                              ),
                            ),
                          );
                        },
                      ),
                    )),
                const SizedBox(height: 12),
              ],

              // Longitudinal Trends Section
              if (primarySpots.isNotEmpty) ...[
                const Text(
                  'Longitudinal Trend (BP History)',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TrendLineChart(
                  primarySpots: primarySpots,
                  secondarySpots:
                      secondarySpots.isNotEmpty ? secondarySpots : null,
                  dateLabels: dateLabels,
                  primaryLabel: 'Systolic',
                  secondaryLabel: 'Diastolic',
                  unit: 'mmHg',
                  minY: 60,
                  maxY: 170,
                ),
                const SizedBox(height: 20),
              ],

              // Linked Follow-Up Tasks
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Follow-Up Tasks',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              CreateFollowUpScreen(preselectedPatient: patient),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Task'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (tasks.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Center(
                    child: Text(
                      'No follow-up tasks currently assigned for this patient.',
                      style:
                          TextStyle(fontSize: 13, color: AppColors.textMuted),
                    ),
                  ),
                )
              else
                Column(
                  children: tasks.map((task) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: TaskCardItem(
                        task: task,
                        showViewPatient: false,
                        onComplete: () {
                          taskProvider.completeTask(task.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Task completed.'),
                              backgroundColor: AppColors.statusNormal,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 24),
              // Safety Notice
              const Center(
                child: Text(
                  AppStrings.clinicalSafetyNotice,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHubButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 15, color: color),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFhirExportDialog(
    BuildContext context,
    PatientModel patient,
    List<HealthReadingModel> readings,
    List<FollowUpTaskModel> tasks,
  ) {
    final patientFhir = FhirConverter.toFhirPatient(patient);
    final obsFhir = readings.take(2).expand((r) => FhirConverter.toFhirObservations(r)).toList();
    final bundle = FhirConverter.createBundle([patientFhir, ...obsFhir]);
    final prettyJson = const JsonEncoder.withIndent('  ').convert(bundle.toJson());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.code_rounded, color: AppColors.primary),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'HL7 FHIR R4 Bundle',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 380,
          child: SingleChildScrollView(
            child: Text(
              prettyJson,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.share_rounded, size: 16),
            label: const Text('Export to EHR'),
            onPressed: () async {
              Navigator.pop(ctx);
              await ShareService.shareText(
                text: prettyJson,
                subject: 'HL7 FHIR R4 Bundle - ${patient.name}',
                chooserTitle: 'Export FHIR R4 JSON Bundle',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('FHIR R4 Bundle ready for EHR integration.'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
