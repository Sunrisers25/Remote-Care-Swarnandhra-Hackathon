import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:remotecare/core/security/rbac_policy.dart';
import 'package:remotecare/core/security/phi_sanitizer.dart';
import 'package:remotecare/core/security/auth_manager.dart';
import 'package:remotecare/core/resilience/circuit_breaker.dart';
import 'package:remotecare/core/resilience/retry_queue.dart';
import 'package:remotecare/core/resilience/idempotency_manager.dart';
import 'package:remotecare/core/engine/anomaly_detection_engine.dart';
import 'package:remotecare/core/interoperability/fhir_converter.dart';
import 'package:remotecare/models/user_model.dart';
import 'package:remotecare/models/patient_model.dart';
import 'package:remotecare/models/consent_model.dart';
import 'package:remotecare/models/health_reading_model.dart';
import 'package:remotecare/models/ai_anomaly_model.dart';
import 'package:remotecare/core/engine/monitoring_engine.dart';
import 'package:remotecare/services/consent_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    IdempotencyManager.clear();
    RetryQueue.clear();
  });

  group('Phase 3: PHI Sanitizer & Data Privacy', () {
    test('Masks names, emails, MRNs, and phone numbers correctly', () {
      expect(PhiSanitizer.maskName('Eleanor Vance'), 'E****** V****');
      expect(PhiSanitizer.maskEmail('eleanor.vance@example.com'), 'e***********e@example.com');
      expect(PhiSanitizer.maskMrn('MRN-90210-XYZ'), 'MRN-***Z');
      expect(PhiSanitizer.maskPhone('+1-555-839-2001'), '***-***-**01');
    });

    test('Sanitizes JSON maps removing raw identifiers', () {
      final raw = {
        'name': 'Eleanor Vance',
        'email': 'eleanor@example.com',
        'systolic': 142,
      };
      final sanitized = PhiSanitizer.sanitizeMap(raw);
      expect(sanitized['name'], '[REDACTED_PHI]');
      expect(sanitized['email'], '[REDACTED_PHI]');
      expect(sanitized['systolic'], 142);
    });
  });

  group('Phase 3: RBAC & Tenant Isolation', () {
    final clinicianUser = UserModel(
      id: 'doc_1',
      name: 'Dr. Sarah',
      email: 'dr.sarah@remotecare.io',
      role: UserRole.clinician,
      organizationId: 'org_metro_health',
      clinicId: 'clinic_downtown',
    );

    final adminUser = UserModel(
      id: 'admin_1',
      name: 'Admin Marcus',
      email: 'admin@remotecare.io',
      role: UserRole.admin,
      organizationId: 'org_metro_health',
      clinicId: 'clinic_downtown',
    );

    final patientUser = UserModel(
      id: 'patient_user_1',
      name: 'Eleanor Vance',
      email: 'eleanor@example.com',
      role: UserRole.patient,
      linkedPatientId: 'p_1',
    );

    final sameOrgPatient = PatientModel(
      id: 'p_1',
      name: 'Eleanor Vance',
      age: 71,
      gender: 'Female',
      primaryCondition: 'Hypertension',
      status: MonitoringStatus.normal,
      latestReadingSummary: '124/82 mmHg',
      lastUpdated: DateTime.now(),
      phone: '+1-555-0101',
      email: 'eleanor@example.com',
      assignedClinician: 'Dr. Sarah Chen, MD',
      organizationId: 'org_metro_health',
      clinicId: 'clinic_downtown',
    );

    final otherOrgPatient = PatientModel(
      id: 'p_99',
      name: 'External Patient',
      age: 50,
      gender: 'Male',
      primaryCondition: 'Diabetes',
      status: MonitoringStatus.normal,
      latestReadingSummary: '118/76 mmHg',
      lastUpdated: DateTime.now(),
      phone: '+1-555-0199',
      email: 'other@example.com',
      assignedClinician: 'Dr. External, MD',
      organizationId: 'org_competing_health',
      clinicId: 'clinic_north',
    );

    test('Allows access when clinician and patient belong to the same organization', () {
      expect(
        () => RbacPolicy.requireViewPatientPermission(
          user: clinicianUser,
          patient: sameOrgPatient,
        ),
        returnsNormally,
      );
    });

    test('Throws TenantAccessDeniedException when attempting cross-tenant access', () {
      expect(
        () => RbacPolicy.requireViewPatientPermission(
          user: clinicianUser,
          patient: otherOrgPatient,
        ),
        throwsA(isA<TenantAccessDeniedException>()),
      );
    });

    test('Validates role capabilities according to least privilege', () {
      expect(RbacPolicy.canResolveSignals(clinicianUser), isTrue);
      expect(RbacPolicy.canAdministerSystem(clinicianUser), isFalse);
      expect(RbacPolicy.canAdministerSystem(adminUser), isTrue);
      expect(RbacPolicy.canModifyCarePlan(patientUser), isFalse);
    });
  });

  group('Phase 3: AuthManager Brute-Force Protection', () {
    test('Tracks failed attempts and triggers lockout at 5 failures', () {
      final email = 'target@remotecare.io';
      AuthManager.recordSuccessfulLogin(email);
      expect(AuthManager.isAccountLocked(email), isFalse);

      for (int i = 0; i < 4; i++) {
        AuthManager.recordFailedAttempt(email);
        expect(AuthManager.isAccountLocked(email), isFalse);
      }

      AuthManager.recordFailedAttempt(email); // 5th failure
      expect(AuthManager.isAccountLocked(email), isTrue);

      // Successful login resets
      AuthManager.recordSuccessfulLogin(email);
      expect(AuthManager.isAccountLocked(email), isFalse);
    });
  });

  group('Phase 3: Consent Management', () {
    test('Initializes default active consent and updates directives', () async {
      final prefs = await SharedPreferences.getInstance();
      final consentService = ConsentService(prefs);

      expect(consentService.hasActiveConsent('p_alex', ConsentType.rpmMonitoring), isTrue);

      // Revoke telehealth consent
      await consentService.updateConsent(
        patientId: 'p_alex',
        consentType: ConsentType.telehealthRecording,
        purpose: 'Telehealth recording test revocation',
        status: ConsentStatus.revoked,
      );

      expect(consentService.hasActiveConsent('p_alex', ConsentType.telehealthRecording), isFalse);
      expect(consentService.hasActiveConsent('p_alex', ConsentType.rpmMonitoring), isTrue);
    });
  });

  group('Phase 3: Idempotency & Replay Protection', () {
    test('Detects duplicate key ingestion within 24-hour window', () {
      const key = 'idem-uuid-999';

      expect(IdempotencyManager.isDuplicate(key), isFalse);
      IdempotencyManager.registerKey(key, {'status': 'processed', 'readingId': 'r_1'});

      expect(IdempotencyManager.isDuplicate(key), isTrue);
      final cached = IdempotencyManager.getCachedResult(key);
      expect(cached?['status'], 'processed');
      expect(cached?['readingId'], 'r_1');
    });

    test('Rejects replayed nonces or stale timestamps from devices', () {
      const deviceId = 'dev_cuff_101';
      final now = DateTime.now();

      // First reading with unique nonce -> valid
      final valid = IdempotencyManager.validateDeviceSecurity(
        deviceId: deviceId,
        nonce: 'nonce_101',
        eventTimestamp: now,
      );
      expect(valid, isTrue);

      // Replay of same nonce -> rejected
      final replayed = IdempotencyManager.validateDeviceSecurity(
        deviceId: deviceId,
        nonce: 'nonce_101',
        eventTimestamp: now,
      );
      expect(replayed, isFalse);

      // Stale timestamp (> 15 minutes ago) -> rejected
      final stale = IdempotencyManager.validateDeviceSecurity(
        deviceId: deviceId,
        nonce: 'nonce_102',
        eventTimestamp: now.subtract(const Duration(minutes: 30)),
      );
      expect(stale, isFalse);

      // Fresh unique nonce -> accepted
      final fresh = IdempotencyManager.validateDeviceSecurity(
        deviceId: deviceId,
        nonce: 'nonce_103',
        eventTimestamp: now,
      );
      expect(fresh, isTrue);
    });
  });

  group('Phase 3: Circuit Breaker Resilience', () {
    test('Transitions from CLOSED -> OPEN -> HALF-OPEN -> CLOSED', () async {
      final breaker = CircuitBreaker(
        name: 'EHR_Gateway',
        failureThreshold: 3,
        resetTimeout: const Duration(milliseconds: 100),
      );

      expect(breaker.state, CircuitState.closed);

      // Fail 3 times
      for (int i = 0; i < 3; i++) {
        try {
          await breaker.execute(() async => throw Exception('500 Gateway Timeout'));
        } catch (_) {}
      }

      // Now OPEN
      expect(breaker.state, CircuitState.open);

      // In OPEN state, fast-fails immediately
      expect(
        () async => await breaker.execute(() async => 'success'),
        throwsA(isA<CircuitBreakerOpenException>()),
      );

      // Wait for reset timeout
      await Future.delayed(const Duration(milliseconds: 150));

      // Next execution puts it in HALF-OPEN and recovers
      final result = await breaker.execute(() async => 'recovered_data');
      expect(result, 'recovered_data');
      expect(breaker.state, CircuitState.closed);
    });

    test('Executes fallback when circuit is OPEN', () async {
      final breaker = CircuitBreaker(
        name: 'Telehealth_Service',
        failureThreshold: 1,
        resetTimeout: const Duration(seconds: 10),
      );

      try {
        await breaker.execute(() async => throw Exception('Service Unavailable'));
      } catch (_) {}

      expect(breaker.state, CircuitState.open);

      final fallbackValue = await breaker.execute(
        () async => 'primary',
        fallback: () async => 'cached_fallback_response',
      );

      expect(fallbackValue, 'cached_fallback_response');
    });
  });

  group('Phase 3: Retry Queue & Dead-Letter Queue (DLQ)', () {
    test('Moves exhausted tasks to DLQ after max retries', () async {
      final task = RetryQueue.enqueue(
        type: 'EHR_SYNC',
        payload: {'patientId': 'p_alex', 'metric': 'blood_pressure'},
        maxRetries: 2,
      );

      expect(RetryQueue.activeTasks, contains(task));

      // Attempt 1: failure
      await RetryQueue.processTask(task, (payload) async => throw Exception('Network timeout 1'));
      expect(task.attemptCount, 1);
      expect(task.status, DeliveryStatus.retrying);

      // Attempt 2: failure -> moves to DLQ
      await RetryQueue.processTask(task, (payload) async => throw Exception('Network timeout 2'));
      expect(task.attemptCount, 2);
      expect(task.status, DeliveryStatus.deadLetter);
      expect(RetryQueue.deadLetterTasks, contains(task));
      expect(RetryQueue.activeTasks, isNot(contains(task)));

      // Re-drive task from DLQ
      RetryQueue.redriveDeadLetterTask(task.id);
      expect(task.status, DeliveryStatus.pending);
      expect(task.attemptCount, 0);
      expect(RetryQueue.activeTasks, contains(task));
    });
  });

  group('Phase 3: AI Statistical Anomaly Detection (Z-score Baseline Deviation)', () {
    test('Calculates rolling baseline and detects anomalies with |z| >= 2.5', () {
      // Normal baseline readings around 120 mmHg
      final baselineReadings = List.generate(
        30,
        (i) => HealthReadingModel(
          id: 'r_base_$i',
          patientId: 'p_1',
          systolic: 120 + (i % 5).toDouble(), // 120-124
          diastolic: 80,
          heartRate: 72,
          timestamp: DateTime.now().subtract(Duration(days: 30 - i)),
        ),
      );

      // Extreme reading: Systolic 165 (far outside normal distribution)
      final extremeReading = HealthReadingModel(
        id: 'r_extreme',
        patientId: 'p_1',
        systolic: 165,
        diastolic: 98,
        heartRate: 85,
        timestamp: DateTime.now(),
      );

      final anomaly = AnomalyDetectionEngine.evaluateReading(
        reading: extremeReading,
        history: baselineReadings,
      );

      expect(anomaly, isNotNull);
      expect(anomaly!.vitalType, 'Blood Pressure (Systolic)');
      expect(anomaly.zScore, greaterThanOrEqualTo(2.5));
      expect(anomaly.confidenceScore, greaterThan(0.8));
      expect(anomaly.explanation, contains('deviates by'));
      expect(anomaly.clinicianDecision, ClinicianDecision.pending);

      // Verify clinician review decision recording
      AnomalyDetectionEngine.recordClinicianReview(
        signalId: anomaly.id,
        decision: ClinicianDecision.accepted,
        reviewedBy: 'doc_sarah',
        rationale: 'Confirmed hypertensive urgency episode',
      );

      final updated = AnomalyDetectionEngine.activeSignals.firstWhere((s) => s.id == anomaly.id);
      expect(updated.clinicianDecision, ClinicianDecision.accepted);
      expect(updated.reviewedBy, 'doc_sarah');
    });

    test('Calculates AI evaluation metrics correctly', () {
      expect(AnomalyDetectionEngine.precision, greaterThan(0.0));
      expect(AnomalyDetectionEngine.recall, greaterThan(0.0));
      expect(AnomalyDetectionEngine.f1Score, greaterThan(0.0));
      expect(AnomalyDetectionEngine.accuracy, greaterThan(0.0));
    });
  });

  group('Phase 3: HL7 FHIR R4 Interoperability', () {
    test('Serializes Patient into valid HL7 FHIR R4 JSON', () {
      final patient = PatientModel(
        id: 'p_fhir_1',
        name: 'Eleanor Vance',
        age: 71,
        gender: 'Female',
        primaryCondition: 'Hypertension',
        status: MonitoringStatus.normal,
        latestReadingSummary: '124/82 mmHg',
        lastUpdated: DateTime.now(),
        phone: '+1-555-0101',
        email: 'eleanor@example.com',
        assignedClinician: 'Dr. Sarah Chen, MD',
        medicalRecordNumber: 'MRN-90210-VANCE',
      );

      final fhirResource = FhirConverter.toFhirPatient(patient);
      final fhirJson = fhirResource.rawJson;

      expect(fhirJson['resourceType'], 'Patient');
      expect(fhirJson['id'], 'p_fhir_1');
      expect(fhirJson['gender'], 'female');
      expect((fhirJson['identifier'] as List).first['value'], 'MRN-90210-VANCE');
      expect((fhirJson['name'] as List).first['family'], 'Vance');
    });

    test('Serializes Blood Pressure Observation into valid HL7 FHIR R4 JSON', () {
      final reading = HealthReadingModel(
        id: 'obs_bp_01',
        patientId: 'p_fhir_1',
        systolic: 148,
        diastolic: 92,
        heartRate: 76,
        timestamp: DateTime.utc(2025, 6, 15, 10, 30),
      );

      final observations = FhirConverter.toFhirObservations(reading);
      expect(observations, isNotEmpty);

      final bpObs = observations.firstWhere((o) => o.id.contains('obs_bp'));
      final fhirJson = bpObs.rawJson;

      expect(fhirJson['resourceType'], 'Observation');
      expect(fhirJson['status'], 'final');
      expect(fhirJson['code']['coding'][0]['code'], '85354-9'); // LOINC BP Panel
      expect((fhirJson['component'] as List), hasLength(2)); // Systolic & Diastolic components
    });

    test('Bundles resources into valid FHIR SearchSet bundle', () {
      final patient = PatientModel(
        id: 'p_1',
        name: 'Eleanor Vance',
        age: 71,
        gender: 'Female',
        primaryCondition: 'Hypertension',
        status: MonitoringStatus.normal,
        latestReadingSummary: '120/80 mmHg',
        lastUpdated: DateTime.now(),
        phone: '+1-555-0101',
        email: 'eleanor@example.com',
        assignedClinician: 'Dr. Sarah Chen, MD',
      );

      final reading = HealthReadingModel(
        id: 'r_1',
        patientId: 'p_1',
        systolic: 120,
        diastolic: 80,
        heartRate: 70,
        timestamp: DateTime.now(),
      );

      final patientResource = FhirConverter.toFhirPatient(patient);
      final obsResources = FhirConverter.toFhirObservations(reading);

      final bundle = FhirConverter.createBundle([patientResource, ...obsResources]);
      final bundleJson = bundle.toJson();

      expect(bundleJson['resourceType'], 'Bundle');
      expect(bundleJson['type'], 'searchset');
      expect(bundleJson['total'], 3); // 1 patient + 2 observations (BP and HR)
    });
  });
}
