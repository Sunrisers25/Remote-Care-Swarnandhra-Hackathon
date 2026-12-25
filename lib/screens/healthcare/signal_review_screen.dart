import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/monitoring_signal_model.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../../widgets/common/status_badge.dart';
import 'create_follow_up_screen.dart';
import 'patient_details_screen.dart';

class SignalReviewScreen extends StatefulWidget {
  const SignalReviewScreen({super.key});

  @override
  State<SignalReviewScreen> createState() => _SignalReviewScreenState();
}

class _SignalReviewScreenState extends State<SignalReviewScreen> {
  bool _showOnlyUnreviewed = true;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final readingProvider = context.watch<ReadingProvider>();
    final patientProvider = context.watch<PatientProvider>();

    final allSignals = readingProvider.allSignals;
    final displayedSignals = _showOnlyUnreviewed
        ? allSignals.where((s) => !s.isReviewed).toList()
        : allSignals;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Monitoring Signals Review'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              color: AppColors.surface,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Showing ${displayedSignals.length} ${_showOnlyUnreviewed ? "Pending" : "Total"} Signals',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  FilterChip(
                    label: const Text('Unreviewed Only'),
                    selected: _showOnlyUnreviewed,
                    selectedColor: AppColors.statusConcerningBg,
                    checkmarkColor: AppColors.statusConcerning,
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _showOnlyUnreviewed
                          ? AppColors.statusConcerningText
                          : AppColors.textSecondary,
                    ),
                    onSelected: (val) => setState(() => _showOnlyUnreviewed = val),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Signals List
            Expanded(
              child: displayedSignals.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline_rounded,
                              size: 48, color: AppColors.statusNormal.withOpacity(0.7)),
                          const SizedBox(height: 12),
                          const Text(
                            'All monitoring signals triaged',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'No concerning vital shifts currently pending clinical review.',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayedSignals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final signal = displayedSignals[index];
                        return _buildSignalCard(context, signal, auth, readingProvider, patientProvider);
                      },
                    ),
            ),
            // Regulatory Footnote
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                AppStrings.clinicalSafetyNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(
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
    );
  }

  Widget _buildSignalCard(
    BuildContext context,
    MonitoringSignalModel signal,
    AuthProvider auth,
    ReadingProvider readingProvider,
    PatientProvider patientProvider,
  ) {
    final isRequiresReview = signal.status == MonitoringStatus.requiresReview;
    final borderColor = isRequiresReview ? AppColors.statusConcerning : AppColors.statusAttention;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: signal.isReviewed ? AppColors.border : borderColor.withOpacity(0.6),
          width: signal.isReviewed ? 1 : 1.5,
        ),
        boxShadow: const [
          BoxShadow(color: AppColors.cardShadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: borderColor.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isRequiresReview ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                        color: borderColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        signal.patientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              StatusBadge(status: signal.status, isCompact: true),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Signal generated ${DateFormatter.formatRelativeTime(signal.createdAt)}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        signal.metricName.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        signal.currentValue,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (signal.previousValue != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'BASELINE / PREV',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.4,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        signal.previousValue!,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                if (signal.deltaSummary != null) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.statusConcerningBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFFECACA)),
                      ),
                      child: Text(
                        signal.deltaSummary!,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.statusConcerningText,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            signal.message,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1E293B),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            AppStrings.monitoringSignalNotice,
            style: TextStyle(
              fontSize: 12,
              fontStyle: FontStyle.italic,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          // Action Buttons
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => PatientDetailsScreen(patientId: signal.patientId),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'View Patient',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF1E293B)),
                  ),
                ),
                const SizedBox(width: 8),
                if (!signal.isReviewed) ...[
                  TextButton(
                    onPressed: () {
                      _showFalseAlarmDialog(context, signal.id, readingProvider, auth);
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFC2410C),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    child: const Text('False Alarm', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 6),
                  ElevatedButton(
                    onPressed: () {
                      readingProvider.markSignalReviewed(
                        signalId: signal.id,
                        reviewerName: auth.currentUser?.title ?? 'Dr. Sarah Chen, MD',
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Signal marked as reviewed with clinical audit record.'),
                          backgroundColor: AppColors.statusNormal,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Mark Reviewed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                ],
                ElevatedButton.icon(
                  onPressed: () {
                    final patient = patientProvider.allPatients.firstWhere(
                      (p) => p.id == signal.patientId,
                      orElse: () => PatientModel(
                        id: signal.patientId,
                        name: signal.patientName,
                        age: 50,
                        gender: 'Unknown',
                        primaryCondition: signal.metricName,
                        status: signal.status,
                        latestReadingSummary: signal.currentValue,
                        lastUpdated: DateTime.now(),
                        phone: '',
                        email: '',
                        assignedClinician: 'Dr. Sarah Chen, MD',
                      ),
                    );

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => CreateFollowUpScreen(
                          preselectedPatient: patient,
                          initialNotes: 'Follow-up regarding ${signal.metricName} change: ${signal.currentValue}',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_task_rounded, size: 15),
                  label: const Text('Create Task', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showFalseAlarmDialog(
    BuildContext context,
    String signalId,
    ReadingProvider readingProvider,
    AuthProvider auth,
  ) {
    String selectedReason = 'Measurement artifact / motion during cuff inflation';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDlgState) => AlertDialog(
          title: const Text('Flag as False Alarm', style: TextStyle(fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Record the clinical rationale for suppressing this monitoring signal:',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedReason,
                decoration: const InputDecoration(
                  labelText: 'Review Rationale',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Measurement artifact / motion during cuff inflation',
                    child: Text('Measurement artifact / motion', style: TextStyle(fontSize: 11)),
                  ),
                  DropdownMenuItem(
                    value: 'Temporary physical exertion prior to measurement',
                    child: Text('Temporary physical exertion', style: TextStyle(fontSize: 11)),
                  ),
                  DropdownMenuItem(
                    value: 'Duplicate test measurement by patient',
                    child: Text('Duplicate test measurement', style: TextStyle(fontSize: 11)),
                  ),
                  DropdownMenuItem(
                    value: 'Other clinical reason',
                    child: Text('Other clinical reason', style: TextStyle(fontSize: 11)),
                  ),
                ],
                onChanged: (val) => setDlgState(() => selectedReason = val!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade800),
              onPressed: () {
                readingProvider.markSignalReviewed(
                  signalId: signalId,
                  reviewerName: '${auth.currentUser?.title ?? "Dr. Sarah Chen, MD"} (False Alarm: $selectedReason)',
                );
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Signal dismissed as false alarm: $selectedReason.'),
                    backgroundColor: Colors.orange.shade900,
                  ),
                );
              },
              child: const Text('Dismiss Signal'),
            ),
          ],
        ),
      ),
    );
  }
}
