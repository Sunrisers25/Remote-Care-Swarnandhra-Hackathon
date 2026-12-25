import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/device_model.dart';
import '../models/follow_up_task_model.dart';
import '../models/health_reading_model.dart';
import '../models/message_model.dart';
import '../models/monitoring_plan_model.dart';
import '../models/monitoring_signal_model.dart';
import '../models/notification_model.dart';
import '../models/patient_history_event_model.dart';
import '../models/patient_model.dart';
import '../models/user_model.dart';
import 'mock_data_seeder.dart';

class StorageService {
  static const String _keyCurrentUser = 'remotecare_current_user';
  static const String _keyPatients = 'remotecare_patients_v2';
  static const String _keyReadings = 'remotecare_readings_v2';
  static const String _keySignals = 'remotecare_signals_v2';
  static const String _keyTasks = 'remotecare_tasks_v2';
  static const String _keyPlans = 'remotecare_plans_v2';
  static const String _keyDevices = 'remotecare_devices_v2';
  static const String _keyMessages = 'remotecare_messages_v2';
  static const String _keyNotifications = 'remotecare_notifications_v2';
  static const String _keyHistory = 'remotecare_history_v2';
  static const String _keySeeded = 'remotecare_is_seeded_v2_1';

  final SharedPreferences _prefs;

  SharedPreferences get prefs => _prefs;

  StorageService(this._prefs);

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    final service = StorageService(prefs);
    await service._ensureInitialDataSeeded();
    return service;
  }

  Future<void> _ensureInitialDataSeeded() async {
    final isSeeded = _prefs.getBool(_keySeeded) ?? false;
    if (!isSeeded) {
      await savePatients(MockDataSeeder.seedPatients());
      await saveReadings(MockDataSeeder.seedReadings());
      await saveSignals(MockDataSeeder.seedSignals());
      await saveTasks(MockDataSeeder.seedTasks());
      await savePlans(MockDataSeeder.seedPlans());
      await saveDevices(MockDataSeeder.seedDevices());
      await saveMessages(MockDataSeeder.seedMessages());
      await saveNotifications(MockDataSeeder.seedNotifications());
      await saveHistory(MockDataSeeder.seedHistory());
      await _prefs.setBool(_keySeeded, true);
    }
  }

  // Session User
  Future<void> saveCurrentUser(UserModel? user) async {
    if (user == null) {
      await _prefs.remove(_keyCurrentUser);
    } else {
      await _prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
    }
  }

  UserModel? getCurrentUser() {
    final jsonStr = _prefs.getString(_keyCurrentUser);
    if (jsonStr == null) return null;
    try {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  // Patients
  Future<void> savePatients(List<PatientModel> patients) async {
    final list = patients.map((p) => p.toJson()).toList();
    await _prefs.setString(_keyPatients, jsonEncode(list));
  }

  List<PatientModel> getPatients() {
    final jsonStr = _prefs.getString(_keyPatients);
    if (jsonStr == null) return MockDataSeeder.seedPatients();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => PatientModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedPatients();
    }
  }

  // Health Readings
  Future<void> saveReadings(List<HealthReadingModel> readings) async {
    final list = readings.map((r) => r.toJson()).toList();
    await _prefs.setString(_keyReadings, jsonEncode(list));
  }

  List<HealthReadingModel> getReadings() {
    final jsonStr = _prefs.getString(_keyReadings);
    if (jsonStr == null) return MockDataSeeder.seedReadings();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => HealthReadingModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedReadings();
    }
  }

  // Signals
  Future<void> saveSignals(List<MonitoringSignalModel> signals) async {
    final list = signals.map((s) => s.toJson()).toList();
    await _prefs.setString(_keySignals, jsonEncode(list));
  }

  List<MonitoringSignalModel> getSignals() {
    final jsonStr = _prefs.getString(_keySignals);
    if (jsonStr == null) return MockDataSeeder.seedSignals();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => MonitoringSignalModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedSignals();
    }
  }

  // Follow-Up Tasks
  Future<void> saveTasks(List<FollowUpTaskModel> tasks) async {
    final list = tasks.map((t) => t.toJson()).toList();
    await _prefs.setString(_keyTasks, jsonEncode(list));
  }

  List<FollowUpTaskModel> getTasks() {
    final jsonStr = _prefs.getString(_keyTasks);
    if (jsonStr == null) return MockDataSeeder.seedTasks();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => FollowUpTaskModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedTasks();
    }
  }

  // Monitoring Plans
  Future<void> savePlans(List<MonitoringPlanModel> plans) async {
    final list = plans.map((p) => p.toJson()).toList();
    await _prefs.setString(_keyPlans, jsonEncode(list));
  }

  List<MonitoringPlanModel> getPlans() {
    final jsonStr = _prefs.getString(_keyPlans);
    if (jsonStr == null) return MockDataSeeder.seedPlans();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => MonitoringPlanModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedPlans();
    }
  }

  // Devices
  Future<void> saveDevices(List<DeviceModel> devices) async {
    final list = devices.map((d) => d.toJson()).toList();
    await _prefs.setString(_keyDevices, jsonEncode(list));
  }

  List<DeviceModel> getDevices() {
    final jsonStr = _prefs.getString(_keyDevices);
    if (jsonStr == null) return MockDataSeeder.seedDevices();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => DeviceModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedDevices();
    }
  }

  // Messages
  Future<void> saveMessages(List<MessageModel> messages) async {
    final list = messages.map((m) => m.toJson()).toList();
    await _prefs.setString(_keyMessages, jsonEncode(list));
  }

  List<MessageModel> getMessages() {
    final jsonStr = _prefs.getString(_keyMessages);
    if (jsonStr == null) return MockDataSeeder.seedMessages();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => MessageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedMessages();
    }
  }

  // Notifications
  Future<void> saveNotifications(List<NotificationModel> notifications) async {
    final list = notifications.map((n) => n.toJson()).toList();
    await _prefs.setString(_keyNotifications, jsonEncode(list));
  }

  List<NotificationModel> getNotifications() {
    final jsonStr = _prefs.getString(_keyNotifications);
    if (jsonStr == null) return MockDataSeeder.seedNotifications();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedNotifications();
    }
  }

  // Patient History Events
  Future<void> saveHistory(List<PatientHistoryEventModel> history) async {
    final list = history.map((h) => h.toJson()).toList();
    await _prefs.setString(_keyHistory, jsonEncode(list));
  }

  List<PatientHistoryEventModel> getHistory() {
    final jsonStr = _prefs.getString(_keyHistory);
    if (jsonStr == null) return MockDataSeeder.seedHistory();
    try {
      final list = jsonDecode(jsonStr) as List<dynamic>;
      return list
          .map((e) =>
              PatientHistoryEventModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return MockDataSeeder.seedHistory();
    }
  }

  // Reset demo data
  Future<void> resetToDemoDefaults() async {
    await _prefs.clear();
    await _ensureInitialDataSeeded();
  }
}
