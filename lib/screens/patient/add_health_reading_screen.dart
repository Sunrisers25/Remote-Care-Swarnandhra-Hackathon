import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../core/engine/reading_validator.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/monitoring_plan_provider.dart';
import '../../providers/patient_provider.dart';
import '../../providers/reading_provider.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/common/custom_text_field.dart';
import 'monitoring_signal_screen.dart';

class AddHealthReadingScreen extends StatefulWidget {
  final String? preselectedMetric;
  final PatientModel? patient;

  const AddHealthReadingScreen({
    super.key,
    this.preselectedMetric,
    this.patient,
  });

  @override
  State<AddHealthReadingScreen> createState() => _AddHealthReadingScreenState();
}

class _AddHealthReadingScreenState extends State<AddHealthReadingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _systolicController = TextEditingController();
  final _diastolicController = TextEditingController();
  final _glucoseController = TextEditingController();
  final _heartRateController = TextEditingController();
  final _spo2Controller = TextEditingController();
  final _weightController = TextEditingController();
  final _tempController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDateTime = DateTime.now();
  String _medicationAdherence = 'Taken as prescribed';
  final List<String> _selectedSymptoms = [];

  final List<String> _commonSymptoms = [
    'Headache',
    'Dizziness',
    'Shortness of breath',
    'Fatigue',
    'Chest discomfort',
    'Palpitations',
    'Cough',
    'Swelling (edema)',
  ];

  @override
  void dispose() {
    _systolicController.dispose();
    _diastolicController.dispose();
    _glucoseController.dispose();
    _heartRateController.dispose();
    _spo2Controller.dispose();
    _weightController.dispose();
    _tempController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _fillHackathonDemoSignal() {
    // 1-Tap quick demo fill for the hackathon flow: BP 150/95
    setState(() {
      _systolicController.text = '150';
      _diastolicController.text = '95';
      _heartRateController.text = '88';
      _medicationAdherence = 'Missed morning medication';
      if (!_selectedSymptoms.contains('Headache')) {
        _selectedSymptoms.add('Headache');
      }
      _notesController.text = 'Felt mild headache and temple throbbing.';
    });
  }

  Future<void> _pickDateTime() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 7)),
      lastDate: DateTime.now(),
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      );

      if (pickedTime != null && mounted) {
        setState(() {
          _selectedDateTime = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  Future<void> _submitReading() async {
    // Check if at least one vital measurement is entered
    final hasBP = _systolicController.text.isNotEmpty ||
        _diastolicController.text.isNotEmpty;
    final hasGlucose = _glucoseController.text.isNotEmpty;
    final hasHR = _heartRateController.text.isNotEmpty;
    final hasSpO2 = _spo2Controller.text.isNotEmpty;
    final hasWeight = _weightController.text.isNotEmpty;
    final hasTemp = _tempController.text.isNotEmpty;

    if (!hasBP && !hasGlucose && !hasHR && !hasSpO2 && !hasWeight && !hasTemp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Please enter at least one health measurement before submitting.'),
          backgroundColor: AppColors.statusConcerning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Strict clinical validation
    if (hasBP) {
      final valBP = ReadingValidator.validateBloodPressure(
        systolicStr: _systolicController.text,
        diastolicStr: _diastolicController.text,
      );
      if (!valBP.isValid) {
        _showValidationError(valBP.errorMessage!);
        return;
      }
    }

    if (hasGlucose) {
      final valGlucose =
          ReadingValidator.validateBloodGlucose(_glucoseController.text);
      if (!valGlucose.isValid) {
        _showValidationError(valGlucose.errorMessage!);
        return;
      }
    }

    if (hasHR) {
      final valHR =
          ReadingValidator.validateHeartRate(_heartRateController.text);
      if (!valHR.isValid) {
        _showValidationError(valHR.errorMessage!);
        return;
      }
    }

    if (hasSpO2) {
      final valSpO2 =
          ReadingValidator.validateOxygenSaturation(_spo2Controller.text);
      if (!valSpO2.isValid) {
        _showValidationError(valSpO2.errorMessage!);
        return;
      }
    }

    if (hasWeight) {
      final valWeight =
          ReadingValidator.validateWeight(_weightController.text);
      if (!valWeight.isValid) {
        _showValidationError(valWeight.errorMessage!);
        return;
      }
    }

    if (hasTemp) {
      final valTemp =
          ReadingValidator.validateTemperature(_tempController.text);
      if (!valTemp.isValid) {
        _showValidationError(valTemp.errorMessage!);
        return;
      }
    }

    // Determine current user / patient
    final auth = context.read<AuthProvider>();
    final patientId = widget.patient?.id ??
        auth.currentUser?.linkedPatientId ??
        'p_alex';
    final patientName = widget.patient?.name ??
        auth.currentUser?.name ??
        'Alex Rivera';

    final readingProvider = context.read<ReadingProvider>();
    final patientProvider = context.read<PatientProvider>();
    final planProvider = context.read<MonitoringPlanProvider>();
    final plan = planProvider.getPlanForPatient(patientId);

    final result = await readingProvider.submitReading(
      patientId: patientId,
      patientName: patientName,
      systolic: double.tryParse(_systolicController.text.trim()),
      diastolic: double.tryParse(_diastolicController.text.trim()),
      bloodGlucose: double.tryParse(_glucoseController.text.trim()),
      heartRate: double.tryParse(_heartRateController.text.trim()),
      oxygenSaturation: double.tryParse(_spo2Controller.text.trim()),
      weight: double.tryParse(_weightController.text.trim()),
      temperature: double.tryParse(_tempController.text.trim()),
      symptoms: _selectedSymptoms,
      medicationAdherence: _medicationAdherence,
      notes: _notesController.text.trim().isNotEmpty
          ? _notesController.text.trim()
          : null,
      timestamp: _selectedDateTime,
      plan: plan,
    );

    // Refresh patient list in background
    patientProvider.loadPatients();

    if (!mounted) return;

    if (result.status == MonitoringStatus.requiresReview ||
        result.isMeaningfulChange) {
      // Navigate to dedicated Monitoring Signal Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MonitoringSignalScreen(
            result: result,
            onDismiss: () => Navigator.of(context).pop(),
          ),
        ),
      );
    } else {
      // Normal or mild reading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.readingSubmittedSuccess),
          backgroundColor: AppColors.statusNormal,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    }
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.statusConcerning,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.patient != null
            ? 'Add Reading for ${widget.patient!.name}'
            : 'Add Health Reading'),
        actions: [
          TextButton.icon(
            onPressed: _fillHackathonDemoSignal,
            icon: const Icon(Icons.flash_on_rounded,
                size: 16, color: AppColors.statusAttention),
            label: const Text(
              'Demo 150/95',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Date/Time selector
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.access_time_rounded,
                            size: 18, color: Color(0xFF0284C7)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'READING TIMESTAMP',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormatter.formatDateTime(_selectedDateTime),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: _pickDateTime,
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0284C7),
                          textStyle: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        child: const Text('Change'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Section 1: Blood Pressure
                _buildCardSection(
                  title: 'Blood Pressure',
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFF0284C7),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _systolicController,
                          label: 'Systolic',
                          hint: '120',
                          suffixText: 'mmHg',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: CustomTextField(
                          controller: _diastolicController,
                          label: 'Diastolic',
                          hint: '80',
                          suffixText: 'mmHg',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 2: Heart Rate & SpO2
                _buildCardSection(
                  title: 'Heart & Oxygen',
                  icon: Icons.monitor_heart_rounded,
                  iconColor: const Color(0xFFE11D48),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _heartRateController,
                          label: 'Heart Rate',
                          hint: '72',
                          suffixText: 'BPM',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: CustomTextField(
                          controller: _spo2Controller,
                          label: 'Oxygen (SpO2)',
                          hint: '98',
                          suffixText: '%',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 3: Blood Glucose & Temperature
                _buildCardSection(
                  title: 'Metabolic & Temperature',
                  icon: Icons.water_drop_rounded,
                  iconColor: const Color(0xFFEA580C),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomTextField(
                          controller: _glucoseController,
                          label: 'Blood Glucose',
                          hint: '105',
                          suffixText: 'mg/dL',
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: CustomTextField(
                          controller: _tempController,
                          label: 'Temperature',
                          hint: '36.7',
                          suffixText: '°C',
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Section 4: Weight
                _buildCardSection(
                  title: 'Body Weight',
                  icon: Icons.scale_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  child: CustomTextField(
                    controller: _weightController,
                    label: 'Current Weight',
                    hint: '68.4',
                    suffixText: 'kg',
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                  ),
                ),
                const SizedBox(height: 16),

                // Section 5: Symptoms Checklist
                _buildCardSection(
                  title: 'Reported Symptoms',
                  icon: Icons.sick_outlined,
                  iconColor: const Color(0xFFD97706),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _commonSymptoms.map((symptom) {
                      final isSelected = _selectedSymptoms.contains(symptom);
                      return FilterChip(
                        label: Text(symptom),
                        selected: isSelected,
                        selectedColor: const Color(0xFFEFF6FF),
                        checkmarkColor: const Color(0xFF0284C7),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF38BDF8)
                              : const Color(0xFFCBD5E1),
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? const Color(0xFF0369A1)
                              : const Color(0xFF334155),
                          fontSize: 12.5,
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                        ),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedSymptoms.add(symptom);
                            } else {
                              _selectedSymptoms.remove(symptom);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                // Section 6: Medication Adherence
                _buildCardSection(
                  title: 'Medication Adherence',
                  icon: Icons.medication_rounded,
                  iconColor: const Color(0xFF0D9488),
                  child: DropdownButtonFormField<String>(
                    initialValue: _medicationAdherence,
                    decoration: InputDecoration(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFF0284C7), width: 1.5),
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Taken as prescribed',
                        child: Text('Taken as prescribed',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ),
                      DropdownMenuItem(
                        value: 'Missed morning medication',
                        child: Text('Missed morning medication',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ),
                      DropdownMenuItem(
                        value: 'Missed evening medication',
                        child: Text('Missed evening medication',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ),
                      DropdownMenuItem(
                        value: 'Delayed dose (> 2 hrs)',
                        child: Text('Delayed dose (> 2 hrs)',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _medicationAdherence = val);
                      }
                    },
                  ),
                ),
                const SizedBox(height: 16),

                // Section 7: Notes / General Observation
                _buildCardSection(
                  title: 'General Observation / Notes',
                  icon: Icons.note_alt_outlined,
                  iconColor: const Color(0xFF475569),
                  child: CustomTextField(
                    controller: _notesController,
                    label: 'Notes for Healthcare Team',
                    hint:
                        'E.g., Felt mild lightheadedness after morning walk...',
                    maxLines: 3,
                  ),
                ),
                const SizedBox(height: 28),

                // Submit Button
                CustomButton(
                  text: 'Submit Health Reading',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: _submitReading,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Text(
                    AppStrings.clinicalSafetyNotice,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF475569),
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  color: iconColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}
