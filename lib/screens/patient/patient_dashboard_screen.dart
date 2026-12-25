import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/device_provider.dart';
import '../../providers/monitoring_plan_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../../widgets/common/pulse_indicator.dart';
import '../../widgets/common/status_badge.dart';
import '../../widgets/health/metric_card.dart';
import '../communication/messages_screen.dart';
import 'add_health_reading_screen.dart';
import 'health_trends_screen.dart';

class PatientDashboardScreen extends StatelessWidget {
  final VoidCallback? onNavigateToTrends;
  final VoidCallback? onNavigateToReadings;

  const PatientDashboardScreen({
    super.key,
    this.onNavigateToTrends,
    this.onNavigateToReadings,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final readingProvider = context.watch<ReadingProvider>();
    final deviceProvider = context.watch<DeviceProvider>();
    final planProvider = context.watch<MonitoringPlanProvider>();
    final patientProvider = context.watch<PatientProvider>();

    final patientId = auth.currentUser?.linkedPatientId ?? 'p_alex';
    final patientName = auth.currentUser?.name ?? 'Alex';
    final firstName = patientName.split(' ').first;

    final patient = patientProvider.allPatients.firstWhere(
      (p) => p.id == patientId,
      orElse: () => PatientModel(
        id: patientId,
        name: patientName,
        age: 52,
        gender: 'Male',
        primaryCondition: 'Essential Hypertension',
        status: MonitoringStatus.normal,
        latestReadingSummary: 'BP: 120/80 mmHg • HR: 72 BPM',
        lastUpdated: DateTime.now(),
        phone: '+1 (555) 234-5678',
        email: 'alex.rivera@example.com',
        assignedClinician: 'Dr. Sarah Chen, MD',
      ),
    );

    final readings = readingProvider.getReadingsForPatient(patientId);
    final latestReading = readingProvider.getLatestReading(patientId);
    final signals = readingProvider.getSignalsForPatient(patientId);
    final hasActiveSignal =
        signals.isNotEmpty && signals.any((s) => !s.isReviewed);
    final plan = planProvider.getPlanForPatient(patientId);
    final devices = deviceProvider.getDevicesForPatient(patientId);

    // Dynamic vitals values based on latest reading or default demo baseline
    final bpText =
        latestReading?.systolic != null && latestReading?.diastolic != null
            ? '${latestReading!.systolic!.round()}/${latestReading.diastolic!.round()}'
            : '120/80';
    final bpStatus = latestReading != null && latestReading.systolic != null
        ? latestReading.status
        : MonitoringStatus.normal;

    final hrText = latestReading?.heartRate != null
        ? '${latestReading!.heartRate!.round()}'
        : '72';

    final spo2Text = latestReading?.oxygenSaturation != null
        ? '${latestReading!.oxygenSaturation!.round()}'
        : '98';

    final glucoseText = latestReading?.bloodGlucose != null
        ? '${latestReading!.bloodGlucose!.round()}'
        : '105';

    final tempText = latestReading?.temperature != null
        ? latestReading!.temperature!.toStringAsFixed(1)
        : '36.7';

    final weightText = latestReading?.weight != null
        ? latestReading!.weight!.toStringAsFixed(1)
        : '68.4';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          displacement: 40,
          onRefresh: () async {
            readingProvider.loadSignals();
            deviceProvider.loadDevices();
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Live Device Connection & Telemetry Status
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    LiveTelemetryTicker(
                      label: 'BLUETOOTH CUFF PAIRED',
                      compact: true,
                    ),
                    Row(
                      children: [
                        Icon(Icons.bluetooth_connected_rounded,
                            size: 14, color: AppColors.primary),
                        SizedBox(width: 4),
                        Text(
                          'Telemetry Active',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Header Greeting
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Good Morning, $firstName',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Program: ${patient.monitoringProgram}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.chat_bubble_outline_rounded,
                            color: AppColors.primary, size: 20),
                      ),
                      tooltip: 'Message Care Team',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MessagesScreen(patient: patient),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Monitoring Status Banner
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: hasActiveSignal
                        ? AppColors.statusConcerningBg.withOpacity(0.6)
                        : AppColors.statusNormalBg.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: hasActiveSignal
                          ? AppColors.statusConcerning.withOpacity(0.5)
                          : AppColors.statusNormal.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: hasActiveSignal
                              ? AppColors.statusConcerning
                              : AppColors.statusNormal,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          hasActiveSignal
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_outline_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasActiveSignal
                                  ? 'Monitoring Signal Active'
                                  : 'Monitoring Status: Stable',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: hasActiveSignal
                                    ? AppColors.statusConcerningText
                                    : AppColors.statusNormalText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              hasActiveSignal
                                  ? 'Recent reading requires clinical review by care team.'
                                  : 'All daily parameters within recommended care targets.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        status: hasActiveSignal
                            ? MonitoringStatus.requiresReview
                            : MonitoringStatus.normal,
                        isCompact: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Action Buttons Row: Manual Entry & Sync Paired Device
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  AddHealthReadingScreen(patient: patient),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Ink(
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.primary,
                                AppColors.primaryAccent
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withOpacity(0.25),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_note_rounded,
                                  color: Colors.white, size: 20),
                              SizedBox(width: 6),
                              Text(
                                'Manual Entry',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (devices.isNotEmpty) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final dev = devices.first;
                            final reading =
                                await deviceProvider.syncDeviceNow(
                              device: dev,
                              patient: patient,
                              readingProvider: readingProvider,
                              plan: plan,
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'Synced with ${dev.name}: ${reading.summaryText}'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            side: const BorderSide(color: AppColors.primary),
                          ),
                          icon: deviceProvider.isSyncing
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : const Icon(Icons.bluetooth_searching_rounded,
                                  size: 18),
                          label: const Text(
                            'Sync Cuff',
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),

                // Personalized Care Plan Targets Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFC7D2FE), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.indigo.withOpacity(0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF2FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFC7D2FE)),
                        ),
                        child: const Icon(Icons.flag_rounded,
                            color: Color(0xFF4338CA), size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Personalized Care Targets (${plan?.programName ?? "Hypertension RPM"})',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Blood Pressure Ceiling: < 138/88 mmHg  •  Frequency: ${plan?.frequency ?? "Twice Daily"}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Metric Cards Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Current Vitals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: onNavigateToTrends ??
                          () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    HealthTrendsScreen(patient: patient),
                              ),
                            );
                          },
                      child: const Text('View Trends'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // 6 Vitals Cards (Structured 2x3 Row Layout for 60/120fps smoothness)
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Heart Rate',
                        value: hrText,
                        unit: 'BPM',
                        status: MonitoringStatus.normal,
                        icon: Icons.monitor_heart_rounded,
                        iconColor: AppColors.primary,
                        iconBgColor: AppColors.primaryLight,
                        subtitle: 'Resting pulse',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Blood Pressure',
                        value: bpText,
                        unit: 'mmHg',
                        status: bpStatus,
                        icon: Icons.favorite_rounded,
                        iconColor: bpStatus == MonitoringStatus.requiresReview
                            ? AppColors.statusConcerning
                            : AppColors.secondary,
                        iconBgColor:
                            bpStatus == MonitoringStatus.requiresReview
                                ? AppColors.statusConcerningBg
                                : AppColors.secondaryLight,
                        subtitle: 'Target: <138/88',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Oxygen Saturation',
                        value: spo2Text,
                        unit: '%',
                        status: MonitoringStatus.normal,
                        icon: Icons.air_rounded,
                        iconColor: Colors.cyan.shade700,
                        iconBgColor: Colors.cyan.shade50,
                        subtitle: 'Target: >95%',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Temperature',
                        value: tempText,
                        unit: '°C',
                        status: MonitoringStatus.normal,
                        icon: Icons.thermostat_rounded,
                        iconColor: Colors.amber.shade800,
                        iconBgColor: Colors.amber.shade50,
                        subtitle: 'Oral reading',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MetricCard(
                        title: 'Blood Glucose',
                        value: glucoseText,
                        unit: 'mg/dL',
                        status: MonitoringStatus.normal,
                        icon: Icons.water_drop_rounded,
                        iconColor: Colors.deepOrange,
                        iconBgColor: Colors.deepOrange.shade50,
                        subtitle: 'Target: 70-130',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: MetricCard(
                        title: 'Weight',
                        value: weightText,
                        unit: 'kg',
                        icon: Icons.scale_rounded,
                        iconColor: Colors.indigo,
                        iconBgColor: Colors.indigo.shade50,
                        subtitle: 'Stable baseline',
                        onTap: onNavigateToTrends,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Recent Readings Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Readings',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (onNavigateToReadings != null)
                      TextButton(
                        onPressed: onNavigateToReadings,
                        child: const Text('See All'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                if (readings.isEmpty)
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
                        Icon(Icons.history_rounded,
                            size: 36, color: AppColors.textMuted),
                        SizedBox(height: 8),
                        Text(
                          'No health readings logged yet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Column(
                    children: [
                      for (int i = 0; i < readings.take(4).length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        RepaintBoundary(
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.health_and_safety_rounded,
                                    color: AppColors.primary,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        readings[i].summaryText,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        DateFormatter.formatDateTime(
                                            readings[i].timestamp),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                    status: readings[i].status, isCompact: true),
                              ],
                            ),
                          ),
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
                      Icon(Icons.shield_outlined,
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
}
