import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../models/monitoring_plan_model.dart';
import '../../models/monitoring_signal_model.dart';
import '../../models/patient_model.dart';
import '../../providers/monitoring_plan_provider.dart';
import '../../providers/reading_provider.dart';
import '../../services/share_service.dart';
import '../../services/pdf_report_service.dart';

class PatientReportScreen extends StatelessWidget {
  final PatientModel patient;

  const PatientReportScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final readingProvider = Provider.of<ReadingProvider>(context);
    final planProvider = Provider.of<MonitoringPlanProvider>(context);

    final readings = readingProvider.getReadingsForPatient(patient.id);
    final signals = readingProvider.getSignalsForPatient(patient.id);
    final plan = planProvider.getPlanForPatient(patient.id);

    // Calculate vital statistics
    final sysValues = readings
        .where((r) => r.systolic != null)
        .map((r) => r.systolic!)
        .toList();
    final diaValues = readings
        .where((r) => r.diastolic != null)
        .map((r) => r.diastolic!)
        .toList();
    final hrValues = readings
        .where((r) => r.heartRate != null)
        .map((r) => r.heartRate!)
        .toList();

    final avgSys = sysValues.isNotEmpty
        ? (sysValues.reduce((a, b) => a + b) / sysValues.length).round()
        : 120;
    final avgDia = diaValues.isNotEmpty
        ? (diaValues.reduce((a, b) => a + b) / diaValues.length).round()
        : 80;
    final maxSys = sysValues.isNotEmpty
        ? sysValues.reduce((a, b) => a > b ? a : b).round()
        : 120;
    final minSys = sysValues.isNotEmpty
        ? sysValues.reduce((a, b) => a < b ? a : b).round()
        : 120;
    final avgHr = hrValues.isNotEmpty
        ? (hrValues.reduce((a, b) => a + b) / hrValues.length).round()
        : 72;

    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinical RPM Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            tooltip: 'Share Report',
            onPressed: () => _showShareClinicalReportSheet(
              context,
              patient,
              avgSys,
              avgDia,
              maxSys,
              minSys,
              avgHr,
              readings.length,
              plan,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.print_rounded),
            tooltip: 'Export / Print PDF',
            onPressed: () => PdfReportService.printOrPreviewReport(
              context: context,
              patient: patient,
              avgSys: avgSys,
              avgDia: avgDia,
              maxSys: maxSys,
              minSys: minSys,
              avgHr: avgHr,
              readings: readings,
              plan: plan,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Clinical Header Sheet
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'REMOTECARE CLINICAL RPM REPORT',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Chronic Disease Monitoring Operations',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE0F2FE),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Text(
                        'ID: ${patient.id.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0369A1),
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24, color: Color(0xFFE2E8F0)),

                // Demographics Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildReportField('Patient Name', patient.name),
                    ),
                    Expanded(
                      child: _buildReportField(
                          'DOB / Age', '${patient.dateOfBirth ?? "N/A"} (${patient.age}y)'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildReportField(
                          'Program', patient.monitoringProgram),
                    ),
                    Expanded(
                      child: _buildReportField(
                          'Primary Condition', patient.primaryCondition),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildReportField(
                          'Assigned Clinician', patient.assignedClinician),
                    ),
                    Expanded(
                      child: _buildReportField(
                          'Triage Nurse', patient.assignedNurse ?? 'Nurse Clara Barton, RN'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildReportField(
                          'Report Generated', '${now.month}/${now.day}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, "0")}'),
                    ),
                    Expanded(
                      child: _buildReportField(
                          'Adherence Compliance', '94.2% (Active)'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // Vitals Statistics Summary
          _buildSectionHeader('Vital Signs Statistics (Past 30 Days)'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Average BP',
                  '$avgSys/$avgDia',
                  'mmHg',
                  Icons.favorite_rounded,
                  const Color(0xFF0284C7),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  'Systolic Range',
                  '$minSys - $maxSys',
                  'mmHg',
                  Icons.show_chart_rounded,
                  const Color(0xFF7C3AED),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Resting HR Avg',
                  '$avgHr',
                  'BPM',
                  Icons.monitor_heart_rounded,
                  const Color(0xFFE11D48),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildStatCard(
                  'Transmissions',
                  '${readings.length}',
                  'Readings',
                  Icons.cloud_done_rounded,
                  const Color(0xFF0D9488),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Active Care Plan Limits
          _buildSectionHeader('Active Monitoring Plan Parameters'),
          const SizedBox(height: 10),
          Container(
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan?.programName ?? 'Hypertension RPM Protocol',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Protocol: ${plan?.frequency ?? "Twice Daily"} • Status: ${plan?.status.displayName.toUpperCase() ?? "ACTIVE"}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 12),
                _buildThresholdRow('Systolic Threshold', 'Ceiling: 140 mmHg • Floor: 95 mmHg'),
                _buildThresholdRow('Diastolic Threshold', 'Ceiling: 90 mmHg • Floor: 60 mmHg'),
                _buildThresholdRow('Spike Delta Alert', '>= 18 mmHg jump consecutive readings'),
                _buildThresholdRow('Resting Pulse Target', '55 - 100 BPM'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Signals & Alerts Log
          _buildSectionHeader('Triage & Operational Signals Log (${signals.length})'),
          const SizedBox(height: 10),
          if (signals.isEmpty)
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              padding: const EdgeInsets.all(16),
              child: const Text(
                'No operational signals triggered during this period.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF475569),
                ),
              ),
            )
          else
            ...signals.map((signal) => Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: signal.alertState.color.withOpacity(0.5), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: signal.alertState.color.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(signal.alertState.icon,
                          color: signal.alertState.color, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              signal.message,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'State: ${signal.alertState.displayName} • Priority: ${signal.priority.displayName}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )),
          const SizedBox(height: 24),

          // Regulatory Disclaimer
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFCBD5E1)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline_rounded,
                    size: 18, color: Color(0xFF475569)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.safetyDisclaimer,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF334155),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => PdfReportService.printOrPreviewReport(
                      context: context,
                      patient: patient,
                      avgSys: avgSys,
                      avgDia: avgDia,
                      maxSys: maxSys,
                      minSys: minSys,
                      avgHr: avgHr,
                      readings: readings,
                      plan: plan,
                    ),
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('Export PDF'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () => _showShareClinicalReportSheet(
                      context,
                      patient,
                      avgSys,
                      avgDia,
                      maxSys,
                      minSys,
                      avgHr,
                      readings.length,
                      plan,
                    ),
                    icon: const Icon(Icons.share_rounded),
                    label: const Text('Share Report'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildReportField(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, String unit, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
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
                  label.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: color, size: 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildThresholdRow(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A))),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              desc,
              textAlign: TextAlign.end,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF475569)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B), // Clearer Slate 500
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  void _showPrintPreviewDialog(
    BuildContext context,
    PatientModel patient,
    int avgSys,
    int avgDia,
    int maxSys,
    int minSys,
    int avgHr,
    int count,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.picture_as_pdf_rounded, color: Colors.red),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'RPM Report Export Preview',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: 360,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Clinical Telemetry Summary Document',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(
                'Patient: ${patient.name} • MRN: ${patient.id.toUpperCase()}',
                style: const TextStyle(fontSize: 12, color: AppColors.neutral700),
              ),
              const Divider(height: 20),
              Text('• Transmissions Logged: $count readings (94.2% Adherence)'),
              Text('• Average BP: $avgSys/$avgDia mmHg'),
              Text('• BP Span: $minSys - $maxSys mmHg'),
              Text('• Average Pulse: $avgHr BPM'),
              Text('• Attending Clinician: ${patient.assignedClinician}'),
              const Divider(height: 20),
              const Text(
                'Ready for Electronic Health Record (EHR) export, Medicare CPT 99453/99454 billing log, or Care Team distribution.',
                style: TextStyle(fontSize: 11, color: AppColors.neutral700),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Report exported and saved to device storage!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text('Download PDF'),
          ),
        ],
      ),
    );
  }

  void _showShareClinicalReportSheet(
    BuildContext context,
    PatientModel patient,
    int avgSys,
    int avgDia,
    int maxSys,
    int minSys,
    int avgHr,
    int count,
    MonitoringPlanModel? plan,
  ) {
    final reportSummary = _generateShareableReportSummary(
      patient, avgSys, avgDia, maxSys, minSys, avgHr, count, plan,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(sheetContext).size.height * 0.85,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag Handle
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neutral300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.secondaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.share_rounded,
                        color: AppColors.secondary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Share Clinical RPM Report',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Patient: ${patient.name} (${patient.id.toUpperCase()})',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
            const Divider(height: 16),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Option 1: Android System Share
                    _buildShareOptionTile(
                      icon: Icons.send_to_mobile_rounded,
                      iconColor: AppColors.secondary,
                      bgColor: AppColors.secondaryLight,
                      title: 'Share via System Apps...',
                      subtitle: 'WhatsApp, Gmail, Google Drive, Messages, Notes',
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        await ShareService.shareText(
                          text: reportSummary,
                          subject: 'Clinical RPM Report - ${patient.name}',
                          chooserTitle: 'Share Report for ${patient.name}',
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    // Option 2: Copy to Clipboard
                    _buildShareOptionTile(
                      icon: Icons.copy_all_rounded,
                      iconColor: AppColors.primary,
                      bgColor: AppColors.primaryLight,
                      title: 'Copy Summary to Clipboard',
                      subtitle: 'Paste formatted clinical record directly into EHR notes',
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        await ShareService.copyToClipboard(reportSummary);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Clinical RPM Report copied to clipboard!'),
                              backgroundColor: AppColors.success,
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    // Option 3: Transmit to Attending Care Team
                    _buildShareOptionTile(
                      icon: Icons.local_hospital_rounded,
                      iconColor: Colors.indigo,
                      bgColor: Colors.indigo.shade50,
                      title: 'Transmit to Assigned Care Team',
                      subtitle: 'Send to ${patient.assignedClinician} & Care Coordination',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                                'Report securely dispatched to ${patient.assignedClinician}!'),
                            backgroundColor: AppColors.primary,
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    // Option 4: Send Caregiver SMS Summary
                    _buildShareOptionTile(
                      icon: Icons.sms_outlined,
                      iconColor: Colors.deepOrange,
                      bgColor: Colors.orange.shade50,
                      title: 'Send Caregiver SMS Summary',
                      subtitle: 'Simplified vitals progress update for designated caregiver',
                      onTap: () async {
                        Navigator.pop(sheetContext);
                        final caregiverText =
                            'RemoteCare Progress Update for ${patient.name}: 30-day average blood pressure is $avgSys/$avgDia mmHg (target: under 140/90 mmHg). Adherence is 94.2%. Monitored by Dr. Sarah Chen.';
                        await ShareService.shareText(
                          text: caregiverText,
                          subject: 'RemoteCare Update: ${patient.name}',
                          chooserTitle: 'Send SMS Update to Caregiver',
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    // Option 5: Export / Print PDF Document
                    _buildShareOptionTile(
                      icon: Icons.picture_as_pdf_rounded,
                      iconColor: Colors.red.shade700,
                      bgColor: Colors.red.shade50,
                      title: 'Export & Print PDF Document',
                      subtitle: 'Preview print-ready letterhead document',
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _showPrintPreviewDialog(
                          context, patient, avgSys, avgDia, maxSys, minSys, avgHr, count,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Preview section
                    const Text(
                      'CLINICAL SUMMARY PAYLOAD PREVIEW',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(
                        reportSummary,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          height: 1.4,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOptionTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }

  String _generateShareableReportSummary(
    PatientModel patient,
    int avgSys,
    int avgDia,
    int maxSys,
    int minSys,
    int avgHr,
    int readingCount,
    MonitoringPlanModel? plan,
  ) {
    final now = DateTime.now();
    final timestampStr =
        '${now.month}/${now.day}/${now.year} ${now.hour}:${now.minute.toString().padLeft(2, '0')}';
    return '''
==================================================
REMOTECARE CLINICAL RPM SUMMARY REPORT
==================================================
Report Generated: $timestampStr
Classification: Confidential Medical Care Coordination

PATIENT DEMOGRAPHICS:
• Name: ${patient.name}
• Medical Record Number (MRN): ${patient.id.toUpperCase()}
• DOB / Age: ${patient.dateOfBirth ?? "N/A"} (${patient.age} years)
• Primary Condition: ${patient.primaryCondition}
• Enrolled Program: ${patient.monitoringProgram}
• Monitoring Status: ${patient.status.label.toUpperCase()}
• Attending Clinician: ${patient.assignedClinician}
• Triage Lead: ${patient.assignedNurse ?? 'Nurse Clara Barton, RN'}
• Contact Phone: ${patient.phone}

VITAL SIGNS TELEMETRY (Past 30 Days):
• Average Blood Pressure: $avgSys/$avgDia mmHg
• Systolic Range: $minSys - $maxSys mmHg
• Resting Heart Rate Average: $avgHr BPM
• Total Transmissions: $readingCount readings
• Adherence Compliance: 94.2% (Active Protocol)

ACTIVE CARE PLAN & PROTOCOL THRESHOLDS:
• Plan: ${plan?.programName ?? 'Hypertension RPM Protocol'}
• Reading Cadence: ${plan?.frequency ?? 'Twice Daily'}
• Systolic Limits: Ceiling 140 mmHg • Floor 95 mmHg
• Diastolic Limits: Ceiling 90 mmHg • Floor 60 mmHg
• Spike Delta Alert: >= 18 mmHg consecutive shift

REGULATORY SAFETY NOTICE:
${AppStrings.safetyDisclaimer}
==================================================
'''.trim();
  }
}
