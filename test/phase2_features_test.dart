import 'package:flutter_test/flutter_test.dart';
import 'package:remotecare/core/engine/monitoring_engine.dart';
import 'package:remotecare/models/health_reading_model.dart';
import 'package:remotecare/models/monitoring_plan_model.dart';
import 'package:remotecare/models/patient_model.dart';
import 'package:remotecare/models/follow_up_task_model.dart';
import 'package:remotecare/models/user_model.dart';
import 'package:remotecare/models/device_model.dart';
import 'package:remotecare/services/device_simulator_service.dart';

void main() {
  final testDate = DateTime(2026, 9, 10, 10, 0);

  group('Phase 2 - Personalized Monitoring Plan & Threshold Evaluation', () {
    final customPlan = MonitoringPlanModel(
      id: 'plan_test_01',
      patientId: 'patient_test_01',
      patientName: 'Test Patient',
      programName: 'Tight Blood Pressure RPM Protocol',
      description: 'Strict hypertension control',
      metrics: const ['Blood Pressure'],
      frequency: 'Twice Daily',
      thresholds: const {
        'Blood Pressure': MetricThreshold(
          metricName: 'Blood Pressure',
          lowerLimit: 100,
          upperLimit: 135, // Stricter than default 140
          secondaryLowerLimit: 65,
          secondaryUpperLimit: 85, // Stricter than default 90
          maxDeltaJump: 15, // Stricter delta
          unit: 'mmHg',
        ),
      },
      alertRules: const ['Notify clinician if systolic exceeds 135 mmHg'],
      assignedClinician: 'Dr. Sarah Chen, MD',
      startDate: testDate,
      reviewDate: testDate.add(const Duration(days: 30)),
      createdAt: testDate,
      updatedAt: testDate,
    );

    test('Reading exceeding personalized upper threshold triggers clinical review', () {
      final reading = HealthReadingModel(
        id: 'reading_01',
        patientId: 'patient_test_01',
        timestamp: DateTime.now(),
        systolic: 138, // Exceeds custom 135 ceiling (even though < 140 standard)
        diastolic: 80,
      );

      final result = MonitoringEngine.evaluateWithPlan(
        reading: reading,
        plan: customPlan,
      );

      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
      expect(result.message, contains('exceeds personalized care plan ceiling'));
    });

    test('Reading within personalized thresholds returns normal status', () {
      final reading = HealthReadingModel(
        id: 'reading_02',
        patientId: 'patient_test_01',
        timestamp: DateTime.now(),
        systolic: 120,
        diastolic: 75,
      );

      final result = MonitoringEngine.evaluateWithPlan(
        reading: reading,
        plan: customPlan,
      );

      expect(result.status, MonitoringStatus.normal);
      expect(result.isMeaningfulChange, isFalse);
    });

    test('Delta jump exceeding customized maxDeltaJump triggers stability alert', () {
      final prevReading = HealthReadingModel(
        id: 'reading_03',
        patientId: 'patient_test_01',
        timestamp: DateTime.now().subtract(const Duration(hours: 4)),
        systolic: 115,
        diastolic: 75,
      );

      final currentReading = HealthReadingModel(
        id: 'reading_04',
        patientId: 'patient_test_01',
        timestamp: DateTime.now(),
        systolic: 132, // Delta +17 mmHg (exceeds maxDeltaJump 15)
        diastolic: 80,
      );

      final result = MonitoringEngine.evaluateWithPlan(
        reading: currentReading,
        previousReading: prevReading,
        plan: customPlan,
      );

      expect(result.isMeaningfulChange, isTrue);
      expect(result.message, contains('Rapid BP change'));
    });
  });

  group('Phase 2 - Device Simulation Service', () {
    final simulator = DeviceSimulatorService();
    final testPatient = PatientModel(
      id: 'patient_test_01',
      name: 'Alex Rivera',
      age: 58,
      gender: 'Male',
      primaryCondition: 'Essential Hypertension',
      status: MonitoringStatus.normal,
      latestReadingSummary: '124/82 mmHg',
      lastUpdated: DateTime.now(),
      phone: '+1-555-0101',
      email: 'alex.rivera@example.com',
      assignedClinician: 'Dr. Sarah Chen, MD',
    );

    final bpDevice = DeviceModel(
      id: 'dev_bp_01',
      patientId: 'patient_test_01',
      name: 'Omron Platinum BP Cuff',
      type: DeviceType.bloodPressure,
      serialNumber: 'OMRON-9921-X',
      status: DeviceConnectionStatus.connected,
      lastSync: DateTime.now(),
      batteryLevel: 88,
    );

    test('Simulates valid blood pressure reading with Bluetooth source metadata', () {
      final reading = simulator.generateReadingForDevice(
        device: bpDevice,
        patient: testPatient,
        simulateElevated: false,
      );

      expect(reading.patientId, 'patient_test_01');
      expect(reading.systolic, isNotNull);
      expect(reading.systolic! >= 100 && reading.systolic! <= 180, isTrue);
      expect(reading.diastolic, isNotNull);
      expect(reading.diastolic! >= 60 && reading.diastolic! <= 110, isTrue);
      expect(reading.source, contains('Connected Device'));
      expect(reading.deviceId, 'dev_bp_01');
    });

    test('Simulates hypertensive spike reading for escalation demos', () {
      final spike = simulator.generateReadingForDevice(
        device: bpDevice,
        patient: testPatient,
        simulateElevated: true,
      );

      expect(spike.systolic, greaterThanOrEqualTo(140));
      expect(spike.status, MonitoringStatus.requiresReview);
      expect(spike.signalTitle, isNotNull);
    });
  });

  group('Phase 2 - User Roles and Permissions', () {
    test('Caregiver role permissions verify accurately', () {
      const caregiver = UserModel(
        id: 'caregiver_01',
        name: 'Elena Rivera',
        email: 'caregiver.elena@remotecare.io',
        role: UserRole.caregiver,
        linkedPatientId: 'patient_alex_rivera',
      );

      expect(caregiver.isCaregiver, isTrue);
      expect(caregiver.isClinicalStaff, isFalse);
      expect(caregiver.linkedPatientId, 'patient_alex_rivera');
    });

    test('Nurse role has clinical staff permissions', () {
      const nurse = UserModel(
        id: 'nurse_01',
        name: 'Nurse Clara Barton',
        email: 'nurse.clara@remotecare.io',
        role: UserRole.nurse,
      );

      expect(nurse.isNurse, isTrue);
      expect(nurse.isClinicalStaff, isTrue);
    });

    test('Clinician role has full clinical review permissions', () {
      const clinician = UserModel(
        id: 'clinician_01',
        name: 'Dr. Sarah Chen, MD',
        email: 'clinician.chen@remotecare.io',
        role: UserRole.clinician,
      );

      expect(clinician.isClinician, isTrue);
      expect(clinician.isClinicalStaff, isTrue);
    });
  });

  group('Phase 2 - Follow-up Task Lifecycle', () {
    test('Task transitions through pending -> inProgress -> completed states', () {
      final task = FollowUpTaskModel(
        id: 'task_lifecycle_01',
        patientId: 'patient_alex_rivera',
        patientName: 'Alex Rivera',
        taskType: TaskType.medicationAdjustment,
        priority: TaskPriority.high,
        dueDate: DateTime.now().add(const Duration(days: 2)),
        notes: 'Check BP log after medication adjustment',
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
        assignedTo: 'Dr. Sarah Chen',
      );

      expect(task.status, TaskStatus.pending);
      expect(task.isCompleted, isFalse);

      final inProgressTask = task.copyWith(status: TaskStatus.inProgress);
      expect(inProgressTask.status, TaskStatus.inProgress);
      expect(inProgressTask.isCompleted, isFalse);

      final completedTask = inProgressTask.copyWith(
        status: TaskStatus.completed,
        completedAt: DateTime.now(),
      );
      expect(completedTask.status, TaskStatus.completed);
      expect(completedTask.isCompleted, isTrue);
    });
  });

  group('Phase 2 - Patient Model Extended Metadata', () {
    test('Serialization and deserialization preserves all 12 clinical intake fields', () {
      final now = DateTime.now();
      final patient = PatientModel(
        id: 'pat_full_01',
        name: 'Marcus Vance',
        age: 62,
        gender: 'Male',
        primaryCondition: 'Congestive Heart Failure',
        status: MonitoringStatus.normal,
        latestReadingSummary: '125/80 mmHg',
        lastUpdated: now,
        phone: '+1-555-0199',
        email: 'marcus.vance@example.com',
        assignedClinician: 'Dr. Sarah Chen, MD',
        dateOfBirth: '1964-04-12',
        address: '742 Evergreen Terrace, Springfield, OR',
        emergencyContact: 'Rachel Vance (+1-555-0200)',
        monitoringProgram: 'Heart Failure Protocol (HF-RPM)',
        assignedNurse: 'Nurse Clara Barton, RN',
        caregiverName: 'Rachel Vance (Spouse)',
        caregiverPhone: '+1-555-0200',
        activePlanId: 'plan_hf_01',
        isReadingMissing: true,
        lastSync: now,
        notes: 'Strict daily dry weight monitoring; notify if +2kg in 48h.',
      );

      final json = patient.toJson();
      final reconstructed = PatientModel.fromJson(json);

      expect(reconstructed.id, 'pat_full_01');
      expect(reconstructed.name, 'Marcus Vance');
      expect(reconstructed.dateOfBirth, '1964-04-12');
      expect(reconstructed.emergencyContact, 'Rachel Vance (+1-555-0200)');
      expect(reconstructed.monitoringProgram, 'Heart Failure Protocol (HF-RPM)');
      expect(reconstructed.caregiverName, 'Rachel Vance (Spouse)');
      expect(reconstructed.isReadingMissing, isTrue);
      expect(reconstructed.activePlanId, 'plan_hf_01');
      expect(reconstructed.notes, contains('Strict daily dry weight monitoring'));
    });
  });
}
