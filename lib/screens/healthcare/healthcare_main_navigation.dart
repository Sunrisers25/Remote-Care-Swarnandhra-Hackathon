import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/reading_provider.dart';
import '../../providers/task_provider.dart';
import 'clinician_profile_screen.dart';
import 'follow_up_tasks_screen.dart';
import 'healthcare_dashboard_screen.dart';
import 'patient_list_screen.dart';
import 'signal_review_screen.dart';

class HealthcareMainNavigation extends StatefulWidget {
  final int initialIndex;

  const HealthcareMainNavigation({super.key, this.initialIndex = 0});

  @override
  State<HealthcareMainNavigation> createState() => _HealthcareMainNavigationState();
}

class _HealthcareMainNavigationState extends State<HealthcareMainNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabSelected(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final readingProvider = context.watch<ReadingProvider>();
    final taskProvider = context.watch<TaskProvider>();

    final pendingSignals = readingProvider.recentSignalsCount;
    final pendingTasks = taskProvider.pendingCount;

    final screens = [
      HealthcareDashboardScreen(
        onNavigateToPatients: () => _onTabSelected(1),
        onNavigateToAlerts: () => _onTabSelected(2),
        onNavigateToTasks: () => _onTabSelected(3),
      ),
      const PatientListScreen(),
      const SignalReviewScreen(),
      const FollowUpTasksScreen(),
      const ClinicianProfileScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFE5E5EA), width: 0.8), // iOS hairline border
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          backgroundColor: AppColors.surface,
          indicatorColor: Colors.transparent,
          elevation: 0,
          destinations: [
            const NavigationDestination(
              icon: Icon(CupertinoIcons.house, size: 22, color: Color(0xFF64748B)),
              selectedIcon: Icon(CupertinoIcons.house_fill, size: 22, color: AppColors.primary),
              label: 'Dashboard',
            ),
            const NavigationDestination(
              icon: Icon(CupertinoIcons.person_2, size: 22, color: Color(0xFF64748B)),
              selectedIcon: Icon(CupertinoIcons.person_2_fill, size: 22, color: AppColors.primary),
              label: 'Patients',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pendingSignals > 0,
                label: Text('$pendingSignals', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.statusConcerning,
                child: const Icon(CupertinoIcons.bell, size: 22, color: Color(0xFF64748B)),
              ),
              selectedIcon: Badge(
                isLabelVisible: pendingSignals > 0,
                label: Text('$pendingSignals', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.statusConcerning,
                child: const Icon(CupertinoIcons.bell_fill, size: 22, color: AppColors.primary),
              ),
              label: 'Alerts',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: pendingTasks > 0,
                label: Text('$pendingTasks', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.primary,
                child: const Icon(CupertinoIcons.checkmark_alt_circle, size: 22, color: Color(0xFF64748B)),
              ),
              selectedIcon: Badge(
                isLabelVisible: pendingTasks > 0,
                label: Text('$pendingTasks', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                backgroundColor: AppColors.primary,
                child: const Icon(CupertinoIcons.checkmark_alt_circle_fill, size: 22, color: AppColors.primary),
              ),
              label: 'Tasks',
            ),
            const NavigationDestination(
              icon: Icon(CupertinoIcons.person_crop_circle, size: 22, color: Color(0xFF64748B)),
              selectedIcon: Icon(CupertinoIcons.person_crop_circle_fill, size: 22, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
