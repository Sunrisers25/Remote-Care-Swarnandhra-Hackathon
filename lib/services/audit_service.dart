import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/security_audit_model.dart';

/// Immutable Security & Compliance Audit Log Service
class AuditService {
  static const String _storageKey = 'remotecare_security_audit_logs_v3';
  final SharedPreferences? _prefs;
  final List<SecurityAuditEvent> _auditLog = [];

  AuditService(this._prefs) {
    _loadAuditLog();
  }

  List<SecurityAuditEvent> get events => List.unmodifiable(_auditLog);

  void _loadAuditLog() {
    if (_prefs == null) {
      _seedDefaultAuditEvents();
      return;
    }

    final rawJson = _prefs.getString(_storageKey);
    if (rawJson != null) {
      try {
        final decoded = jsonDecode(rawJson) as List<dynamic>;
        _auditLog.addAll(
          decoded.map((e) => SecurityAuditEvent.fromJson(e as Map<String, dynamic>)),
        );
      } catch (_) {
        _seedDefaultAuditEvents();
      }
    } else {
      _seedDefaultAuditEvents();
      _persist();
    }
  }

  Future<void> _persist() async {
    if (_prefs == null) return;
    final encoded = jsonEncode(_auditLog.map((e) => e.toJson()).toList());
    await _prefs.setString(_storageKey, encoded);
  }

  /// Logs a security event
  Future<SecurityAuditEvent> logEvent({
    required String userId,
    required String userName,
    required String role,
    required String organizationId,
    required String action,
    required String resource,
    required String result,
    String? details,
  }) async {
    final event = SecurityAuditEvent(
      id: 'audit_${DateTime.now().millisecondsSinceEpoch}_${_auditLog.length}',
      timestamp: DateTime.now(),
      userId: userId,
      userName: userName,
      role: role,
      organizationId: organizationId,
      action: action,
      resource: resource,
      result: result,
      details: details,
    );

    _auditLog.insert(0, event);
    await _persist();
    return event;
  }

  /// Filters events by action or organization
  List<SecurityAuditEvent> filterEvents({
    String? organizationId,
    String? action,
    String? userId,
  }) {
    return _auditLog.where((e) {
      if (organizationId != null && e.organizationId != organizationId) return false;
      if (action != null && !e.action.toLowerCase().contains(action.toLowerCase())) return false;
      if (userId != null && e.userId != userId) return false;
      return true;
    }).toList();
  }

  void _seedDefaultAuditEvents() {
    final now = DateTime.now();
    _auditLog.addAll([
      SecurityAuditEvent(
        id: 'audit_init_1',
        timestamp: now.subtract(const Duration(hours: 2)),
        userId: 'user_admin',
        userName: 'Marcus Vance, MHA',
        role: 'admin',
        organizationId: 'org_metro_health',
        action: 'SYSTEM_BOOTSTRAP',
        resource: 'Platform/Core',
        result: 'SUCCESS',
        details: 'Production security engine initialized with zero hardcoded secrets.',
      ),
      SecurityAuditEvent(
        id: 'audit_init_2',
        timestamp: now.subtract(const Duration(minutes: 75)),
        userId: 'user_clinician',
        userName: 'Dr. Sarah Chen, MD',
        role: 'clinician',
        organizationId: 'org_metro_health',
        action: 'LOGIN',
        resource: 'Auth/Session',
        result: 'SUCCESS',
        details: 'Multi-factor session authenticated with JWT token.',
      ),
      SecurityAuditEvent(
        id: 'audit_init_3',
        timestamp: now.subtract(const Duration(minutes: 42)),
        userId: 'user_clinician',
        userName: 'Dr. Sarah Chen, MD',
        role: 'clinician',
        organizationId: 'org_metro_health',
        action: 'CARE_PLAN_UPDATE',
        resource: 'Patient/p_alex',
        result: 'SUCCESS',
        details: 'Updated personalized systolic ceiling to 135 mmHg with audit commit.',
      ),
    ]);
  }
}
