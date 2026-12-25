import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/consent_model.dart';

/// Patient Consent Management Service for HIPAA & GDPR compliance
class ConsentService {
  static const String _storageKey = 'remotecare_patient_consents_v3';
  final SharedPreferences? _prefs;
  final List<ConsentRecord> _consents = [];

  ConsentService(this._prefs) {
    _loadConsents();
  }

  List<ConsentRecord> get consents => List.unmodifiable(_consents);

  void _loadConsents() {
    if (_prefs == null) {
      _seedDefaultConsents();
      return;
    }

    final rawJson = _prefs.getString(_storageKey);
    if (rawJson != null) {
      try {
        final decoded = jsonDecode(rawJson) as List<dynamic>;
        _consents.addAll(
          decoded.map((e) => ConsentRecord.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        _seedDefaultConsents();
      }
    } else {
      _seedDefaultConsents();
      _persist();
    }
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    final encoded = jsonEncode(_consents.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
  }

  /// Retrieves all consent records for a specific patient
  List<ConsentRecord> getConsentsForPatient(String patientId) {
    final existing = _consents.where((c) => c.patientId == patientId).toList();
    if (existing.isNotEmpty) return existing;

    // Seed standard defaults for this patient
    final now = DateTime.now();
    final seeded = [
      ConsentRecord(
        id: 'c_${patientId}_rpm',
        patientId: patientId,
        consentType: ConsentType.rpmMonitoring,
        purpose: 'Continuous remote monitoring of vital signs for chronic care management.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 30)),
        version: 'v1.0',
        source: 'Clinical Intake Portal',
      ),
      ConsentRecord(
        id: 'c_${patientId}_caregiver',
        patientId: patientId,
        consentType: ConsentType.caregiverAccess,
        purpose: 'Authorize designated family caregiver to monitor vitals and coordinate with clinical care team.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 28)),
        version: 'v1.0',
        source: 'Patient Mobile App',
      ),
      ConsentRecord(
        id: 'c_${patientId}_telehealth',
        patientId: patientId,
        consentType: ConsentType.telehealthRecording,
        purpose: 'Audio-visual telehealth consultations with clinicians and nursing staff.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 25)),
        version: 'v1.0',
        source: 'Patient Mobile App',
      ),
      ConsentRecord(
        id: 'c_${patientId}_research',
        patientId: patientId,
        consentType: ConsentType.researchDataSharing,
        purpose: 'De-identified longitudinal health data sharing for chronic disease clinical research.',
        status: ConsentStatus.pending,
        timestamp: now.subtract(const Duration(days: 10)),
        version: 'v1.0',
        source: 'Patient Mobile App',
      ),
    ];

    _consents.addAll(seeded);
    _persist();
    return seeded;
  }

  /// Checks if a patient has currently active granted consent for a specific type
  bool hasActiveConsent(String patientId, ConsentType type) {
    return _consents.any(
      (c) => c.patientId == patientId && c.consentType == type && c.isGranted,
    );
  }

  /// Updates or records a consent decision
  Future<ConsentRecord> updateConsent({
    required String patientId,
    required ConsentType consentType,
    required String purpose,
    required ConsentStatus status,
    String source = 'Patient Mobile App',
  }) async {
    final now = DateTime.now();
    final index = _consents.indexWhere(
      (c) => c.patientId == patientId && c.consentType == consentType,
    );

    ConsentRecord record;
    if (index != -1) {
      record = _consents[index].copyWith(
        status: status,
        timestamp: now,
        revokedTimestamp: status == ConsentStatus.revoked ? now : null,
        source: source,
      );
      _consents[index] = record;
    } else {
      record = ConsentRecord(
        id: 'consent_${now.millisecondsSinceEpoch}_${_consents.length}',
        patientId: patientId,
        consentType: consentType,
        purpose: purpose,
        status: status,
        timestamp: now,
        version: 'v1.0',
        revokedTimestamp: status == ConsentStatus.revoked ? now : null,
        source: source,
      );
      _consents.insert(0, record);
    }

    await _persist();
    return record;
  }

  void _seedDefaultConsents() {
    final now = DateTime.now();
    _consents.addAll([
      ConsentRecord(
        id: 'c_alex_rpm',
        patientId: 'p_alex',
        consentType: ConsentType.rpmMonitoring,
        purpose: 'Continuous remote monitoring of blood pressure and vital signs for chronic hypertension management.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 30)),
        version: 'v1.0',
        source: 'Clinical Intake Portal',
      ),
      ConsentRecord(
        id: 'c_alex_caregiver',
        patientId: 'p_alex',
        consentType: ConsentType.caregiverAccess,
        purpose: 'Authorized designated family caregiver (Elena Rivera) to monitor vitals and coordinate with clinical care team.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 28)),
        version: 'v1.0',
        source: 'Patient Mobile App',
      ),
      ConsentRecord(
        id: 'c_alex_telehealth',
        patientId: 'p_alex',
        consentType: ConsentType.telehealthRecording,
        purpose: 'Audio-visual telehealth consultations with Dr. Sarah Chen and care nurses.',
        status: ConsentStatus.granted,
        timestamp: now.subtract(const Duration(days: 25)),
        version: 'v1.0',
        source: 'Patient Mobile App',
      ),
    ]);
  }
}
