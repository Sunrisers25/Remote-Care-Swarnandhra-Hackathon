import 'package:flutter_test/flutter_test.dart';
import 'package:remotecare/core/engine/monitoring_engine.dart';
import 'package:remotecare/models/follow_up_task_model.dart';
import 'package:remotecare/models/user_model.dart';
import 'package:remotecare/providers/reading_provider.dart';
import 'package:remotecare/repositories/patient_repository.dart';
import 'package:remotecare/repositories/reading_repository.dart';
import 'package:remotecare/repositories/task_repository.dart';
import 'package:remotecare/services/auth_service.dart';
import 'package:remotecare/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('RemoteCare Phase 1 End-to-End Clinical Journey Test', () {
    late StorageService storageService;
    late AuthService authService;
    late PatientRepository patientRepo;
    late ReadingRepository readingRepo;
    late TaskRepository taskRepo;
    late ReadingProvider readingProvider;

    setUp(() async {
      // In-memory mock preferences for clean test sandbox
      SharedPreferences.setMockInitialValues({});
      storageService = await StorageService.init();
      authService = AuthService(storageService);
      patientRepo = PatientRepository(storageService);
      readingRepo = ReadingRepository(storageService);
      taskRepo = TaskRepository(storageService);
      readingProvider = ReadingProvider(readingRepo, patientRepo);
    });

    test('Complete Hackathon Workflow: Patient Input -> Monitoring Signal -> Clinician Triage -> Task Completion', () async {
      // 1. Verify initial seeded clinical roster
      final initialPatients = patientRepo.getAllPatients();
      expect(initialPatients.length, greaterThanOrEqualTo(8));

      final alexBefore = initialPatients.firstWhere((p) => p.id == 'p_alex');
      expect(alexBefore.status, MonitoringStatus.normal);

      // 2. Patient Login Flow
      final patientUser = await authService.login(
        email: 'patient@remotecare.demo',
        password: 'demo123',
        requestedRole: UserRole.patient,
      );
      expect(patientUser.role, UserRole.patient);
      expect(patientUser.linkedPatientId, 'p_alex');

      // 3. Patient Submits Concerning Vitals Reading (BP: 150/95 mmHg)
      final evalResult = await readingProvider.submitReading(
        patientId: 'p_alex',
        patientName: 'Alex Rivera',
        systolic: 150,
        diastolic: 95,
        heartRate: 88,
        symptoms: ['Headache', 'Mild dizziness'],
        medicationAdherence: 'Missed morning medication',
        notes: 'Felt mild headache after morning work.',
      );

      // 4. Verify Monitoring Engine Evaluation Outcome
      expect(evalResult.status, MonitoringStatus.requiresReview);
      expect(evalResult.isMeaningfulChange, isTrue);
      expect(evalResult.deltaSummary, isNotNull);

      // 5. Verify Patient Roster Status Updated
      final alexAfter = patientRepo.getPatientById('p_alex');
      expect(alexAfter, isNotNull);
      expect(alexAfter!.status, MonitoringStatus.requiresReview);
      expect(alexAfter.latestReadingSummary, contains('150/95'));

      // 6. Verify Monitoring Signal Automatically Generated in Queue
      final unreviewedSignals = readingRepo.getAllSignals().where((s) => !s.isReviewed).toList();
      final alexSignal = unreviewedSignals.firstWhere((s) => s.patientId == 'p_alex');
      expect(alexSignal.metricName, 'Blood Pressure');
      expect(alexSignal.currentValue, contains('150/95'));
      expect(alexSignal.status, MonitoringStatus.requiresReview);

      // 7. Healthcare Clinician Login Flow
      await authService.logout();
      final clinicianUser = await authService.login(
        email: 'clinician@remotecare.demo',
        password: 'demo123',
        requestedRole: UserRole.healthcare,
      );
      expect(clinicianUser.role, UserRole.healthcare);

      // 8. Clinician Triages and Marks Signal Reviewed
      await readingRepo.markSignalReviewed(
        signalId: alexSignal.id,
        reviewerName: clinicianUser.title ?? 'Dr. Sarah Chen, MD',
      );

      final updatedSignals = readingRepo.getSignalsForPatient('p_alex');
      expect(updatedSignals.first.isReviewed, isTrue);

      // 9. Clinician Creates "Call Patient" Follow-Up Task
      final newTask = FollowUpTaskModel(
        id: 'task_e2e_01',
        patientId: 'p_alex',
        patientName: 'Alex Rivera',
        taskType: TaskType.callPatient,
        priority: TaskPriority.high,
        dueDate: DateTime.now(),
        notes: 'Assess headache severity and advise BP cuff recalibration.',
        status: TaskStatus.pending,
        createdAt: DateTime.now(),
        assignedTo: clinicianUser.title ?? 'Dr. Sarah Chen, MD',
      );

      await taskRepo.addTask(newTask);

      final pendingTasks = taskRepo.getPendingTasks();
      expect(pendingTasks.any((t) => t.id == 'task_e2e_01'), isTrue);

      // 10. Complete the Follow-Up Task
      await taskRepo.completeTask('task_e2e_01');

      final allTasks = taskRepo.getAllTasks();
      final completedTask = allTasks.firstWhere((t) => t.id == 'task_e2e_01');
      expect(completedTask.status, TaskStatus.completed);
      expect(completedTask.completedAt, isNotNull);
    });
  });
}
