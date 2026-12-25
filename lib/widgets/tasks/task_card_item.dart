import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/follow_up_task_model.dart';

class TaskCardItem extends StatelessWidget {
  final FollowUpTaskModel task;
  final VoidCallback? onComplete;
  final VoidCallback? onViewPatient;
  final bool showViewPatient;

  const TaskCardItem({
    super.key,
    required this.task,
    this.onComplete,
    this.onViewPatient,
    this.showViewPatient = true,
  });

  @override
  Widget build(BuildContext context) {
    Color priorityColor;
    Color priorityBg;

    switch (task.priority) {
      case TaskPriority.normal:
        priorityColor = AppColors.primary;
        priorityBg = AppColors.primaryLight;
        break;
      case TaskPriority.high:
        priorityColor = AppColors.statusAttention;
        priorityBg = AppColors.statusAttentionBg;
        break;
      case TaskPriority.urgent:
        priorityColor = AppColors.statusConcerning;
        priorityBg = AppColors.statusConcerningBg;
        break;
    }

    final isCompleted = task.status == TaskStatus.completed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isCompleted ? const Color(0xFFF8FAFC) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? const Color(0xFFE2E8F0) : const Color(0xFFCBD5E1),
          width: 1.2,
        ),
        boxShadow: isCompleted
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Priority Chip
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFFE2E8F0) : priorityBg,
                  borderRadius: BorderRadius.circular(8),
                  border: isCompleted
                      ? null
                      : Border.all(color: priorityColor.withOpacity(0.4), width: 1),
                ),
                child: Text(
                  'PRIORITY: ${task.priority.displayName.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: isCompleted ? const Color(0xFF64748B) : priorityColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              // Status
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted ? const Color(0xFFDCFCE7) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCompleted ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isCompleted ? Icons.check_circle_rounded : Icons.schedule_rounded,
                      size: 13,
                      color: isCompleted ? const Color(0xFF166534) : const Color(0xFF475569),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      task.status.displayName,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: isCompleted ? const Color(0xFF166534) : const Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${task.taskType.displayName.toUpperCase()}: ${task.patientName.toUpperCase()}',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: isCompleted ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
              decoration: isCompleted ? TextDecoration.lineThrough : null,
              letterSpacing: -0.2,
            ),
          ),
          if (task.notes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              task.notes,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                color: isCompleted ? const Color(0xFF94A3B8) : const Color(0xFF475569),
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.event_note_rounded, size: 15, color: Color(0xFF64748B)),
                  const SizedBox(width: 5),
                  Text(
                    'Due: ${DateFormatter.formatDueDisplay(task.dueDate)}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!isCompleted && onComplete != null)
                    ElevatedButton.icon(
                      onPressed: onComplete,
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Complete'),
                      style: ElevatedButton.styleFrom(
                        foregroundColor: Colors.white,
                        backgroundColor: const Color(0xFF16A34A),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  if (showViewPatient && onViewPatient != null) ...[
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: onViewPatient,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF0284C7),
                        side: const BorderSide(color: Color(0xFF0284C7), width: 1.2),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: const Text('View Patient'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
