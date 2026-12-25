import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/follow_up_task_model.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';

class CreateFollowUpScreen extends StatefulWidget {
  final PatientModel? preselectedPatient;
  final String? initialNotes;
  final TaskPriority initialPriority;
  final TaskType initialTaskType;

  const CreateFollowUpScreen({
    super.key,
    this.preselectedPatient,
    this.initialNotes,
    this.initialPriority = TaskPriority.high,
    this.initialTaskType = TaskType.callPatient,
  });

  @override
  State<CreateFollowUpScreen> createState() => _CreateFollowUpScreenState();
}

class _CreateFollowUpScreenState extends State<CreateFollowUpScreen> {
  final _formKey = GlobalKey<FormState>();

  PatientModel? _selectedPatient;
  late TaskType _selectedTaskType;
  late TaskPriority _selectedPriority;
  DateTime _dueDate = DateTime.now();
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _selectedPatient = widget.preselectedPatient;
    _selectedTaskType = widget.initialTaskType;
    _selectedPriority = widget.initialPriority;
    _notesController = TextEditingController(
      text: widget.initialNotes ??
          'Review recent vital signs shift, check medication adherence, and assess clinical symptoms.',
    );
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
    );
    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _submitTask() async {
    if (_selectedPatient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a patient for this follow-up.'),
          backgroundColor: AppColors.statusConcerning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_notesController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter clinical follow-up instructions or notes.'),
          backgroundColor: AppColors.statusConcerning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final auth = context.read<AuthProvider>();
    final taskProvider = context.read<TaskProvider>();

    await taskProvider.createTask(
      patientId: _selectedPatient!.id,
      patientName: _selectedPatient!.name,
      taskType: _selectedTaskType,
      priority: _selectedPriority,
      dueDate: _dueDate,
      notes: _notesController.text.trim(),
      assignedTo: auth.currentUser?.title ?? 'Dr. Sarah Chen, MD',
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Follow-up task created.'),
        backgroundColor: AppColors.statusNormal,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final patientProvider = context.watch<PatientProvider>();
    final allPatients = patientProvider.allPatients;

    // Default to first patient if none preselected
    if (_selectedPatient == null && allPatients.isNotEmpty) {
      _selectedPatient = allPatients.first;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Follow-Up Task'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Patient Picker Dropdown
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x060F172A), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TARGET PATIENT',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<PatientModel>(
                        initialValue: _selectedPatient,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        items: allPatients.map((p) {
                          return DropdownMenuItem<PatientModel>(
                            value: p,
                            child: Text(
                              '${p.name} (${p.age}y, ${p.primaryCondition})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: widget.preselectedPatient == null
                            ? (p) => setState(() => _selectedPatient = p)
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Task Type Selector
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x060F172A), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TASK TYPE',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 10,
                        children: TaskType.values.map((type) {
                          final isSelected = _selectedTaskType == type;
                          return ChoiceChip(
                            label: Text(type.displayName),
                            selected: isSelected,
                            selectedColor: const Color(0xFFECFDF5), // Soft Mint
                            backgroundColor: const Color(0xFFF8FAFC),
                            side: BorderSide(
                              color: isSelected ? const Color(0xFF059669) : const Color(0xFFCBD5E1),
                              width: isSelected ? 1.6 : 1.2,
                            ),
                            labelStyle: TextStyle(
                              color: isSelected ? const Color(0xFF065F46) : const Color(0xFF334155),
                              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                              fontSize: 13,
                            ),
                            checkmarkColor: const Color(0xFF059669),
                            onSelected: (_) => setState(() => _selectedTaskType = type),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Priority Selector
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x060F172A), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PRIORITY LEVEL',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF64748B),
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: TaskPriority.values.map((priority) {
                          final isSelected = _selectedPriority == priority;
                          Color activeBg;
                          Color activeBorder;
                          Color activeText;

                          switch (priority) {
                            case TaskPriority.normal:
                              activeBg = const Color(0xFFF1F5F9);
                              activeBorder = const Color(0xFF0F172A);
                              activeText = const Color(0xFF0F172A);
                              break;
                            case TaskPriority.high:
                              activeBg = const Color(0xFFFEF3C7);
                              activeBorder = const Color(0xFFD97706);
                              activeText = const Color(0xFF92400E);
                              break;
                            case TaskPriority.urgent:
                              activeBg = const Color(0xFFFFE4E6);
                              activeBorder = const Color(0xFFE11D48);
                              activeText = const Color(0xFF9F1239);
                              break;
                          }

                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: InkWell(
                                onTap: () => setState(() => _selectedPriority = priority),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: isSelected ? activeBg : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected ? activeBorder : const Color(0xFFCBD5E1),
                                      width: isSelected ? 1.8 : 1.2,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      if (isSelected) ...[
                                        Icon(Icons.check_rounded, size: 16, color: activeText),
                                        const SizedBox(width: 4),
                                      ],
                                      Text(
                                        priority.displayName,
                                        style: TextStyle(
                                          color: isSelected ? activeText : const Color(0xFF334155),
                                          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Due Date Picker
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x060F172A), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DUE DATE',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF64748B),
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DateFormatter.formatDateOnly(_dueDate),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A), // Slate 900
                              letterSpacing: -0.2,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.calendar_month_rounded, size: 16),
                        label: const Text('Change Date', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          foregroundColor: const Color(0xFF0F172A),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.2),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _pickDueDate,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Notes Field
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                    boxShadow: const [
                      BoxShadow(color: Color(0x060F172A), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: CustomTextField(
                    controller: _notesController,
                    label: 'Clinical Notes & Next Steps',
                    hint: 'E.g., Call patient to assess headache symptoms and confirm BP cuff sizing...',
                    maxLines: 4,
                  ),
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: 'Create Follow-Up',
                  icon: Icons.add_task_rounded,
                  backgroundColor: AppColors.secondary,
                  onPressed: _submitTask,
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
