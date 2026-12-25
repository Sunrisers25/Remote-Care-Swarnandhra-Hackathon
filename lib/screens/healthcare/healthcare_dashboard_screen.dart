import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/pulse_indicator.dart';
import '../../widgets/common/status_badge.dart';
import '../enrollment/patient_enrollment_screen.dart';
import '../../services/sms_service.dart';
import 'patient_details_screen.dart';

class HealthcareDashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToPatients;
  final VoidCallback? onNavigateToAlerts;
  final VoidCallback? onNavigateToTasks;

  const HealthcareDashboardScreen({
    super.key,
    this.onNavigateToPatients,
    this.onNavigateToAlerts,
    this.onNavigateToTasks,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final patientProvider = context.watch<PatientProvider>();
    final readingProvider = context.watch<ReadingProvider>();
    final taskProvider = context.watch<TaskProvider>();

    final clinicianName = auth.currentUser?.name ?? 'Dr. Sarah Chen, MD';

    // Summary counts
    final totalPatients = patientProvider.totalMonitoredCount;
    final needsReview = patientProvider.needsReviewCount;
    final pendingTasks = taskProvider.pendingCount;
    final recentSignals = readingProvider.recentSignalsCount;
    final missingReadings = patientProvider.missingReadingsCount;

    final patientsRequiringAttention =
        patientProvider.patientsRequiringAttention;
    final missingPatients = patientProvider.missingReadingsPatients;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          displacement: 40,
          onRefresh: () async {
            patientProvider.refresh();
            readingProvider.loadSignals();
            taskProvider.loadTasks();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Telemetry Ticker Header
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LiveTelemetryTicker(
                      label: 'LIVE TELEMETRY STREAM',
                      compact: false,
                    ),
                    Text(
                      'Shift: On-Call Tele-RPM',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF475569), // Darker slate
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Clinician Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RemoteCare RPM',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          clinicianName,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF047857), // Crisp Emerald 700
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PatientEnrollmentScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20), // Apple pill button
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(CupertinoIcons.person_badge_plus, size: 17),
                      label: const Text(
                        'Enroll Patient',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: -0.2),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // 4 Summary Metric Cards (2x2 Grid) - Bevel Telemetry Card Style
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'PATIENTS MONITORED',
                        value: '$totalPatients',
                        subtitle: 'Enrolled in RPM',
                        icon: CupertinoIcons.person_2_fill,
                        color: AppColors.primary,
                        bgColor: const Color(0xFFF1F5F9),
                        onTap: onNavigateToPatients,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'NEEDS REVIEW',
                        value: '$needsReview',
                        subtitle: 'Concerning vitals',
                        icon: CupertinoIcons.exclamationmark_triangle_fill,
                        color: AppColors.statusConcerning,
                        bgColor: AppColors.statusConcerningBg,
                        onTap: onNavigateToPatients,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'FOLLOW-UPS',
                        value: '$pendingTasks',
                        subtitle: 'Pending actions',
                        icon: CupertinoIcons.doc_text_fill,
                        color: AppColors.secondary,
                        bgColor: AppColors.secondaryLight,
                        onTap: onNavigateToTasks,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSummaryCard(
                        title: 'RECENT SIGNALS',
                        value: '$recentSignals',
                        subtitle: 'Unreviewed shifts',
                        icon: CupertinoIcons.waveform_path_ecg,
                        color: AppColors.gaugeHeart,
                        bgColor: const Color(0xFFEFF6FF),
                        onTap: onNavigateToAlerts,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Adherence / Missing Readings Alert Queue - Bevel Floating Card
                if (missingReadings > 0) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFFED7AA), width: 1.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06EA580C),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(CupertinoIcons.bell_fill,
                                  color: Color(0xFFEA580C), size: 16),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'ADHERENCE ALERT: $missingReadings OVERDUE',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.3,
                                  color: Color(0xFFC2410C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ...missingPatients.take(2).map((p) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '• ${p.name} (${p.monitoringProgram}) - Last sync ${DateFormatter.formatRelativeTime(p.lastUpdated)}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textPrimary),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  InkWell(
                                    onTap: () {
                                      final message =
                                          'Hello ${p.name}, this is Dr. Sarah Chen, MD from RemoteCare. '
                                          'Your daily vitals reading for the ${p.monitoringProgram} program is overdue. '
                                          'Please submit your reading in the RemoteCare app today.';

                                      SmsService.promptAndSendSms(
                                        context: context,
                                        defaultPhone: p.phone,
                                        patientName: p.name,
                                        defaultMessage: message,
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(CupertinoIcons.chat_bubble_fill, size: 11, color: AppColors.primary),
                                          SizedBox(width: 4),
                                          Text('Nudge',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.primary,
                                              )),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],

                // Main Section: Patients Requiring Attention
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Patients Requiring Attention',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (onNavigateToPatients != null)
                      TextButton(
                        onPressed: onNavigateToPatients,
                        child: const Text('View All'),
                      ),
                  ],
                ),
                const SizedBox(height: 12),

                if (patientsRequiringAttention.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.check_circle_outline_rounded,
                            size: 40, color: AppColors.statusNormal),
                        SizedBox(height: 10),
                        Text(
                          'No critical patient alerts pending review',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'All monitored vitals are within protocol targets.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      for (int i = 0; i < patientsRequiringAttention.length; i++) ...[
                        if (i > 0) const SizedBox(height: 12),
                        RepaintBoundary(
                          child: _buildAttentionPatientCard(
                              context, patientsRequiringAttention[i]),
                        ),
                      ],
                    ],
                  ),
                const SizedBox(height: 24),

                // Regulatory Safety Disclaimer
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline_rounded,
                          size: 16, color: AppColors.textSecondary),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.clinicalSafetyNotice,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20), // Bevel soft squircle
          border: Border.all(color: const Color(0xFFF1F5F9), width: 1.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x060F172A),
              blurRadius: 14,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 19),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B), // Clearer Slate 500
                letterSpacing: 0.5,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155), // Much clearer Slate 700
                letterSpacing: -0.1,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttentionPatientCard(
      BuildContext context, PatientModel patient) {
    final isRequiresReview = patient.status == MonitoringStatus.requiresReview;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isRequiresReview
              ? AppColors.statusConcerning.withOpacity(0.6)
              : AppColors.statusAttention.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 8,
            offset: Offset(0, 3),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Age ${patient.age} • ${patient.primaryCondition}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                        letterSpacing: -0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: patient.status),
            ],
          ),
          const Divider(height: 22, color: Color(0xFFF1F5F9)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'LATEST READING',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF64748B),
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      patient.latestReadingSummary,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isRequiresReview
                            ? AppColors.statusConcerning
                            : AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(CupertinoIcons.time,
                            size: 13, color: Color(0xFF64748B)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Last updated: ${DateFormatter.formatRelativeTime(patient.lastUpdated)}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PatientDetailsScreen(patientId: patient.id),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20), // Apple pill
                  ),
                  elevation: 0,
                ),
                child: const Text('Review',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: -0.2)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
