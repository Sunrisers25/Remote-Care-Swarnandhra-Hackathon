import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/engine/monitoring_engine.dart';
import '../../models/monitoring_plan_model.dart';
import '../../models/patient_history_event_model.dart';
import '../../models/patient_model.dart';
import '../../providers/communication_provider.dart';
import '../../providers/monitoring_plan_provider.dart';
import '../../providers/patient_provider.dart';

class PatientEnrollmentScreen extends StatefulWidget {
  const PatientEnrollmentScreen({super.key});

  @override
  State<PatientEnrollmentScreen> createState() =>
      _PatientEnrollmentScreenState();
}

class _PatientEnrollmentScreenState extends State<PatientEnrollmentScreen> {
  final _formKey = GlobalKey<FormState>();
  static const _uuid = Uuid();

  // Controllers for 12 intake fields
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  final _caregiverNameController = TextEditingController();
  final _caregiverPhoneController = TextEditingController();
  final _notesController = TextEditingController();

  String _gender = 'Female';
  String _condition = 'Essential Hypertension';
  String _program = 'Hypertension RPM';
  String _assignedClinician = 'Dr. Sarah Chen, MD';
  String _assignedNurse = 'Nurse Clara Barton, RN';
  String _monitoringFrequency = 'Twice Daily';

  bool _isSubmitting = false;

  final List<String> _genderOptions = ['Female', 'Male', 'Non-Binary', 'Other'];
  final List<String> _conditionOptions = [
    'Essential Hypertension',
    'Stage 2 Hypertension',
    'Type 2 Diabetes Mellitus',
    'Congestive Heart Failure (CHF)',
    'Chronic Obstructive Pulmonary (COPD)',
    'Chronic Kidney Disease (CKD)',
    'Gestational Hypertension',
    'Persistent Moderate Asthma',
    'Post-MI Cardiac Recovery',
  ];
  final List<String> _programOptions = [
    'Hypertension RPM',
    'Diabetes Mellitus RPM',
    'Heart Failure Care Plan',
    'COPD Telemonitoring',
    'Renal Care RPM',
    'Antenatal RPM Program',
    'Cardiac Rehabilitation RPM',
  ];
  final List<String> _clinicianOptions = [
    'Dr. Sarah Chen, MD',
    'Dr. Michael Roberts, MD',
    'Dr. Emily Taylor, DO',
  ];
  final List<String> _nurseOptions = [
    'Nurse Clara Barton, RN',
    'Nurse Jason Hayes, BSN',
    'Nurse Linda Wei, RN',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _emergencyContactController.dispose();
    _caregiverNameController.dispose();
    _caregiverPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _fillSamplePatient() {
    setState(() {
      _nameController.text = 'Eleanor Vance';
      _dobController.text = '1966-08-22';
      _ageController.text = '59';
      _gender = 'Female';
      _condition = 'Essential Hypertension';
      _program = 'Hypertension RPM';
      _phoneController.text = '+1 (555) 839-2041';
      _emailController.text = 'eleanor.vance@example.com';
      _addressController.text = '445 Rosewood Ave, Portland, OR';
      _emergencyContactController.text =
          'Arthur Vance (Son) - +1 (555) 839-2049';
      _caregiverNameController.text = 'Arthur Vance';
      _caregiverPhoneController.text = '+1 (555) 839-2049';
      _assignedClinician = 'Dr. Sarah Chen, MD';
      _assignedNurse = 'Nurse Clara Barton, RN';
      _monitoringFrequency = 'Twice Daily';
      _notesController.text =
          'Newly diagnosed elevated BP. Recommended for smart Bluetooth cuff monitoring and sodium reduction coaching.';
    });
  }

  Future<void> _submitEnrollment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final patientId = 'p_${_uuid.v4().substring(0, 8)}';
      final planId = 'plan_${_uuid.v4().substring(0, 8)}';
      final now = DateTime.now();
      final age = int.tryParse(_ageController.text.trim()) ?? 50;

      final patient = PatientModel(
        id: patientId,
        name: _nameController.text.trim(),
        age: age,
        gender: _gender,
        primaryCondition: _condition,
        status: MonitoringStatus.normal,
        latestReadingSummary: 'Pending initial transmission',
        lastUpdated: now,
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        assignedClinician: _assignedClinician,
        dateOfBirth: _dobController.text.trim(),
        address: _addressController.text.trim(),
        emergencyContact: _emergencyContactController.text.trim(),
        monitoringProgram: _program,
        assignedNurse: _assignedNurse,
        caregiverName: _caregiverNameController.text.trim().isNotEmpty
            ? _caregiverNameController.text.trim()
            : null,
        caregiverPhone: _caregiverPhoneController.text.trim().isNotEmpty
            ? _caregiverPhoneController.text.trim()
            : null,
        activePlanId: planId,
        notes: _notesController.text.trim(),
      );

      // Create initial customized plan thresholds
      final plan = MonitoringPlanModel(
        id: planId,
        patientId: patientId,
        patientName: patient.name,
        programName: _program,
        description: 'Standard protocol for $_condition',
        metrics: ['Blood Pressure', 'Heart Rate'],
        frequency: _monitoringFrequency,
        thresholds: {
          'Blood Pressure': const MetricThreshold(
            metricName: 'Blood Pressure',
            lowerLimit: 95,
            upperLimit: 140,
            secondaryLowerLimit: 60,
            secondaryUpperLimit: 90,
            maxDeltaJump: 20,
            unit: 'mmHg',
          ),
          'Heart Rate': const MetricThreshold(
            metricName: 'Heart Rate',
            lowerLimit: 55,
            upperLimit: 100,
            unit: 'BPM',
          ),
        },
        alertRules: [
          'Alert if Systolic >= 140 mmHg or Diastolic >= 90 mmHg',
          'Notify care team if reading is overdue by 24h',
        ],
        assignedClinician: _assignedClinician,
        startDate: now,
        reviewDate: now.add(const Duration(days: 90)),
        createdAt: now,
        updatedAt: now,
      );

      // Save patient and plan
      final patientProvider =
          Provider.of<PatientProvider>(context, listen: false);
      final planProvider =
          Provider.of<MonitoringPlanProvider>(context, listen: false);
      final commProvider =
          Provider.of<CommunicationProvider>(context, listen: false);

      await patientProvider.enrollPatient(patient);
      await planProvider.createPlan(
        patientId: plan.patientId,
        patientName: plan.patientName,
        programName: plan.programName,
        description: plan.description,
        metrics: plan.metrics,
        frequency: plan.frequency,
        thresholds: plan.thresholds,
        alertRules: plan.alertRules,
        assignedClinician: plan.assignedClinician,
      );

      // Log intake audit event
      await commProvider.logHistoryEvent(
        patientId: patientId,
        title: 'RPM Patient Enrolled',
        description:
            'Enrolled into $_program by $_assignedClinician. Protocol: $_monitoringFrequency.',
        type: HistoryEventType.enrollment,
        actorName: _assignedClinician,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${patient.name} successfully enrolled into RemoteCare!',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to enroll patient: $e'),
          backgroundColor: AppColors.criticalAlert,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'RPM Enrollment',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _fillSamplePatient,
              icon: const Icon(Icons.auto_fix_high_rounded, size: 16),
              label: const Text('Auto-Fill', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                backgroundColor: const Color(0xFFF1F5F9),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          children: [
            // Header Card - Bevel Clean Intake Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFEDF2F7), width: 1.2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x060F172A),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.person_add_alt_1_rounded,
                        color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Clinical Intake Wizard',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Complete intake to configure remote telemetry thresholds.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF64748B),
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Section 1: Demographics
            _buildSectionHeader('1. Patient Demographics & Identity'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Legal Name *',
                hintText: 'e.g. Eleanor Vance',
                prefixIcon: Icon(Icons.person_rounded),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Name is required' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _dobController,
                    decoration: const InputDecoration(
                      labelText: 'Date of Birth *',
                      hintText: 'YYYY-MM-DD',
                      prefixIcon: Icon(Icons.calendar_today_rounded),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'DOB required'
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Age *',
                      hintText: 'e.g. 59',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _gender,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Gender *',
                prefixIcon: Icon(Icons.transgender_rounded),
              ),
              items: _genderOptions
                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _gender = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number *',
                hintText: '+1 (555) 000-0000',
                prefixIcon: Icon(Icons.phone_rounded),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Phone required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email Address *',
                hintText: 'patient@example.com',
                prefixIcon: Icon(Icons.email_rounded),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Email required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Residential Address',
                hintText: 'Street, City, State, ZIP',
                prefixIcon: Icon(Icons.home_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // Section 2: Clinical Care Assignment
            _buildSectionHeader('2. Clinical Program & Primary Condition'),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _condition,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Primary Chronic Condition *',
                prefixIcon: Icon(Icons.medical_services_rounded),
              ),
              items: _conditionOptions
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _condition = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _program,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Enrolled RPM Program *',
                prefixIcon: Icon(Icons.health_and_safety_rounded),
              ),
              items: _programOptions
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _program = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _assignedClinician,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Assigned Clinician *',
                prefixIcon: Icon(Icons.local_hospital_rounded),
              ),
              items: _clinicianOptions
                  .map((doc) =>
                      DropdownMenuItem(value: doc, child: Text(doc)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _assignedClinician = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _assignedNurse,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Assigned Nurse *',
                prefixIcon: Icon(Icons.badge_rounded),
              ),
              items: _nurseOptions
                  .map((rn) =>
                      DropdownMenuItem(value: rn, child: Text(rn)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _assignedNurse = v);
              },
            ),
            const SizedBox(height: 24),

            // Section 3: Caregiver & Emergency Contacts
            _buildSectionHeader('3. Emergency & Caregiver Coordination'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _emergencyContactController,
              decoration: const InputDecoration(
                labelText: 'Emergency Contact (Name & Phone) *',
                hintText: 'e.g. Arthur Vance (Son) - +1 (555) 839-2049',
                prefixIcon: Icon(Icons.contact_emergency_rounded),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Emergency contact required'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _caregiverNameController,
              decoration: const InputDecoration(
                labelText: 'Appointed Caregiver Name',
                hintText: 'e.g. Arthur Vance',
                prefixIcon: Icon(Icons.family_restroom_rounded),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _caregiverPhoneController,
              decoration: const InputDecoration(
                labelText: 'Caregiver Phone',
                hintText: '+1 (555) 000-0000',
                prefixIcon: Icon(Icons.phone_iphone_rounded),
              ),
            ),
            const SizedBox(height: 24),

            // Section 4: Clinical Notes
            _buildSectionHeader('4. Intake Notes & Initial Care Instructions'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Clinical Intake Notes',
                hintText:
                    'Document initial baselines, medication plan, or monitoring preferences...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),

            // Submit Button
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitEnrollment,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.how_to_reg_rounded),
                label: Text(
                  _isSubmitting
                      ? 'Enrolling Patient...'
                      : 'Complete RPM Intake & Activate Care Plan',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Color(0xFF64748B),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
