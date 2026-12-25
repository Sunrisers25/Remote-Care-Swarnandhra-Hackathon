import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/task_provider.dart';
import '../../widgets/tasks/task_card_item.dart';
import 'create_follow_up_screen.dart';
import 'patient_details_screen.dart';

class FollowUpTasksScreen extends StatefulWidget {
  const FollowUpTasksScreen({super.key});

  @override
  State<FollowUpTasksScreen> createState() => _FollowUpTasksScreenState();
}

class _FollowUpTasksScreenState extends State<FollowUpTasksScreen> {
  int _selectedTabIndex = 0; // 0: Pending, 1: Completed

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final pendingTasks = taskProvider.pendingTasks;
    final completedTasks = taskProvider.completedTasks;
    final displayedTasks = _selectedTabIndex == 0 ? pendingTasks : completedTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Follow-Up Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Create Task',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const CreateFollowUpScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Tabs: Pending vs Completed
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 0 ? AppColors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedTabIndex == 0
                              ? const [
                                  BoxShadow(
                                    color: AppColors.cardShadow,
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Pending (${pendingTasks.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedTabIndex == 0 ? FontWeight.bold : FontWeight.w500,
                              color: _selectedTabIndex == 0 ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTabIndex = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedTabIndex == 1 ? AppColors.surface : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: _selectedTabIndex == 1
                              ? const [
                                  BoxShadow(
                                    color: AppColors.cardShadow,
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            'Completed (${completedTasks.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: _selectedTabIndex == 1 ? FontWeight.bold : FontWeight.w500,
                              color: _selectedTabIndex == 1 ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Tasks List
            Expanded(
              child: displayedTasks.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _selectedTabIndex == 0
                                ? Icons.task_alt_rounded
                                : Icons.inventory_2_outlined,
                            size: 48,
                            color: AppColors.textMuted.withOpacity(0.5),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _selectedTabIndex == 0
                                ? 'No pending follow-up tasks'
                                : 'No completed tasks recorded',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedTabIndex == 0
                                ? 'All assigned clinical action items are completed.'
                                : 'Completed actions will appear here.',
                            style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      itemCount: displayedTasks.length,
                      itemBuilder: (context, index) {
                        final task = displayedTasks[index];
                        return TaskCardItem(
                          task: task,
                          showViewPatient: true,
                          onViewPatient: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PatientDetailsScreen(patientId: task.patientId),
                              ),
                            );
                          },
                          onComplete: () {
                            taskProvider.completeTask(task.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Follow-up task for ${task.patientName} completed.'),
                                backgroundColor: AppColors.statusNormal,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                AppStrings.clinicalSafetyNotice,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
