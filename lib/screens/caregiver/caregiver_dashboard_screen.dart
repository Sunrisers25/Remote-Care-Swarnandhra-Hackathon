import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../auth/role_selection_screen.dart';
import '../communication/messages_screen.dart';
import '../healthcare/device_management_screen.dart';
import '../patient/add_health_reading_screen.dart';
import '../patient/health_trends_screen.dart';

class CaregiverDashboardScreen extends StatefulWidget {
  const CaregiverDashboardScreen({super.key});

  @override
  State<CaregiverDashboardScreen> createState() =>
      _CaregiverDashboardScreenState();
}

class _CaregiverDashboardScreenState extends State<CaregiverDashboardScreen> {
  // Checklist states
  bool _medicationConfirmed = true;
  bool _eveningCheckConfirmed = false;
  bool _dietConfirmed = true;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final patientProvider = Provider.of<PatientProvider>(context);
    final readingProvider = Provider.of<ReadingProvider>(context);

    // Linked patient for demo caregiver is Alex Rivera (p_alex)
    final linkedPatientId = authProvider.currentUser?.linkedPatientId ?? 'p_alex';
    final patient = patientProvider.allPatients.firstWhere(
      (p) => p.id == linkedPatientId,
      orElse: () => patientProvider.allPatients.first,
    );

    final latestReading = readingProvider.getLatestReading(patient.id);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('RemoteCare Caregiver Portal'),
            Text(
              'Caring for ${patient.name}',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Switch Account / Logout',
            onPressed: () async {
              await authProvider.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (_) => const RoleSelectionScreen(),
                  ),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        displacement: 40,
        onRefresh: () async {
          patientProvider.refresh();
          readingProvider.loadSignals();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Caregiver Welcome Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE9D5FF), width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purple.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAF5FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE9D5FF)),
                    ),
                    child: const Icon(Icons.family_restroom_rounded,
                        color: Color(0xFF7E22CE), size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome, ${authProvider.currentUser?.name ?? "Elena Rivera"}',
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                            letterSpacing: -0.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Primary Family Caregiver for ${patient.name}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B21A8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.verified_user_rounded,
                                size: 14, color: Color(0xFF16A34A)),
                            const SizedBox(width: 4),
                            const Text(
                              'Authorized Caregiver Access',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Patient Status & Vitals Card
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
                    children: [
                      Expanded(
                        child: Text(
                          '${patient.name.toUpperCase()}  •  CURRENT STATUS',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            color: Color(0xFF475569),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _buildStatusBadge(patient.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    latestReading != null
                        ? latestReading.summaryText
                        : patient.latestReadingSummary,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Program: ${patient.monitoringProgram}  •  Clinician: ${patient.assignedClinician}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: Color(0xFFE2E8F0)),
                  const SizedBox(height: 14),

                  // Quick action buttons for caregiver
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddHealthReadingScreen(patient: patient),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_circle_outline_rounded,
                              size: 18),
                          label: const Text('Log Reading', style: TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    DeviceManagementScreen(patient: patient),
                              ),
                            );
                          },
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: const Text('Sync Cuff', style: TextStyle(fontWeight: FontWeight.w700)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Caregiver Today's Checklist
            Text(
              'TODAY\'S CARE CHECKLIST',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppColors.neutral700,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: AppColors.neutral300),
              ),
              child: Column(
                children: [
                  CheckboxListTile(
                    title: const Text('Morning Lisinopril 10mg Taken',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Taken at 8:00 AM with breakfast'),
                    value: _medicationConfirmed,
                    onChanged: (val) {
                      setState(() => _medicationConfirmed = val ?? false);
                    },
                    secondary: const Icon(Icons.medication_rounded,
                        color: AppColors.primary),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Evening Blood Pressure Check',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Scheduled between 6:00 PM - 8:00 PM'),
                    value: _eveningCheckConfirmed,
                    onChanged: (val) {
                      setState(() => _eveningCheckConfirmed = val ?? false);
                    },
                    secondary: const Icon(Icons.favorite_rounded,
                        color: Colors.redAccent),
                  ),
                  const Divider(height: 1),
                  CheckboxListTile(
                    title: const Text('Low-Sodium Meal Prep',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                    subtitle: const Text('Target sodium < 2,000 mg/day'),
                    value: _dietConfirmed,
                    onChanged: (val) {
                      setState(() => _dietConfirmed = val ?? false);
                    },
                    secondary: const Icon(Icons.restaurant_rounded,
                        color: Colors.green),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Care Coordination Hub
            Text(
              'CARE COORDINATION & SUPPORT',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8,
                color: AppColors.neutral700,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildActionTile(
                    title: 'Message Team',
                    subtitle: 'Direct clinical chat',
                    icon: Icons.chat_rounded,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MessagesScreen(patient: patient),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionTile(
                    title: 'Health Trends',
                    subtitle: 'View vital charts',
                    icon: Icons.insights_rounded,
                    color: Colors.teal,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => HealthTrendsScreen(patient: patient),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildActionTile(
                    title: 'Call Triage Nurse',
                    subtitle: 'Nurse Clara Barton',
                    icon: Icons.phone_in_talk_rounded,
                    color: Colors.green,
                    onTap: () => _showCallDialog(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildActionTile(
                    title: 'Devices & Cuff',
                    subtitle: 'Check battery & sync',
                    icon: Icons.devices_rounded,
                    color: Colors.purple,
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
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(MonitoringStatus status) {
    Color bg;
    Color fg;
    String label;

    switch (status) {
      case MonitoringStatus.normal:
        bg = AppColors.normalSurface;
        fg = AppColors.normalDark;
        label = 'NORMAL';
        break;
      case MonitoringStatus.attention:
        bg = AppColors.attentionSurface;
        fg = AppColors.attentionDark;
        label = 'ATTENTION';
        break;
      case MonitoringStatus.requiresReview:
        bg = AppColors.criticalSurface;
        fg = AppColors.criticalDark;
        label = 'REQUIRES REVIEW';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.neutral700),
            ),
          ],
        ),
      ),
    );
  }

  void _showCallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.phone_in_talk_rounded, color: Colors.green),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'RPM Nurse Support',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Call Nurse Clara Barton, RN directly for non-emergency vital inquiries or cuff troubleshooting:',
              style: TextStyle(fontSize: 13),
            ),
            SizedBox(height: 12),
            Text(
              '+1 (555) 019-2834',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary),
            ),
            SizedBox(height: 8),
            Text(
              'Hours: Monday - Friday, 8:00 AM - 6:00 PM PST',
              style: TextStyle(fontSize: 11, color: AppColors.neutral700),
            ),
          ],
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
                  content: Text('Calling RPM Care Team...'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            icon: const Icon(Icons.call_rounded),
            label: const Text('Place Call'),
          ),
        ],
      ),
    );
  }
}
