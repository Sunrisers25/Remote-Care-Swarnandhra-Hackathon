import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'health_trends_screen.dart';
import 'patient_dashboard_screen.dart';
import 'patient_profile_screen.dart';
import 'patient_tasks_screen.dart';
import 'reading_history_screen.dart';

class PatientMainNavigation extends StatefulWidget {
  final int initialIndex;

  const PatientMainNavigation({super.key, this.initialIndex = 0});

  @override
  State<PatientMainNavigation> createState() => _PatientMainNavigationState();
}

class _PatientMainNavigationState extends State<PatientMainNavigation> {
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
    final screens = [
      PatientDashboardScreen(
        onNavigateToTrends: () => _onTabSelected(2),
        onNavigateToReadings: () => _onTabSelected(1),
      ),
      const ReadingHistoryScreen(),
      const HealthTrendsScreen(),
      const PatientTasksScreen(),
      const PatientProfileScreen(),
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
            top: BorderSide(color: Color(0xFFE5E5EA), width: 0.8), // iOS hairline
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _onTabSelected,
          backgroundColor: AppColors.surface,
          indicatorColor: Colors.transparent,
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(CupertinoIcons.house, size: 23, color: Color(0xFF8E8E93)),
              selectedIcon: Icon(CupertinoIcons.house_fill, size: 23, color: AppColors.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.doc_plaintext, size: 23, color: Color(0xFF8E8E93)),
              selectedIcon: Icon(CupertinoIcons.doc_plaintext, size: 23, color: AppColors.primary),
              label: 'Readings',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.waveform_path_ecg, size: 23, color: Color(0xFF8E8E93)),
              selectedIcon: Icon(CupertinoIcons.waveform_path_ecg, size: 23, color: AppColors.primary),
              label: 'Trends',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.checkmark_circle, size: 23, color: Color(0xFF8E8E93)),
              selectedIcon: Icon(CupertinoIcons.checkmark_circle_fill, size: 23, color: AppColors.primary),
              label: 'Tasks',
            ),
            NavigationDestination(
              icon: Icon(CupertinoIcons.person_crop_circle, size: 23, color: Color(0xFF8E8E93)),
              selectedIcon: Icon(CupertinoIcons.person_crop_circle_fill, size: 23, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
