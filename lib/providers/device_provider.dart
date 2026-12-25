import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/device_model.dart';
import '../models/health_reading_model.dart';
import '../models/monitoring_plan_model.dart';
import '../models/patient_model.dart';
import '../repositories/device_repository.dart';
import '../services/device_simulator_service.dart';
import 'reading_provider.dart';

class DeviceProvider extends ChangeNotifier {
  final DeviceRepository _repository;
  final DeviceSimulatorService _simulator;
  static const _uuid = Uuid();

  List<DeviceModel> _devices = [];
  bool _isSyncing = false;
  String? _syncingDeviceId;

  DeviceProvider(this._repository, this._simulator) {
    loadDevices();
  }

  List<DeviceModel> get allDevices => _devices;
  bool get isSyncing => _isSyncing;
  String? get syncingDeviceId => _syncingDeviceId;

  void loadDevices() {
    _devices = _repository.getAllDevices();
    notifyListeners();
  }

  List<DeviceModel> getDevicesForPatient(String patientId) {
    return _devices.where((d) => d.patientId == patientId).toList();
  }

  Future<void> registerDevice({
    required String patientId,
    required String name,
    required DeviceType type,
    required String modelNumber,
    required String serialNumber,
    bool isCellular = false,
  }) async {
    final now = DateTime.now();
    final device = DeviceModel(
      id: _uuid.v4(),
      patientId: patientId,
      name: name,
      type: type,
      modelNumber: modelNumber,
      serialNumber: serialNumber,
      status: DeviceConnectionStatus.connected,
      registeredAt: now,
      lastSync: now,
      batteryLevel: 95,
      isCellular: isCellular,
    );

    await _repository.registerDevice(device);
    loadDevices();
  }

  /// Triggers an interactive telemetry sync for the device
  Future<HealthReadingModel> syncDeviceNow({
    required DeviceModel device,
    required PatientModel patient,
    required ReadingProvider readingProvider,
    MonitoringPlanModel? plan,
    bool simulateElevated = false,
  }) async {
    _isSyncing = true;
    _syncingDeviceId = device.id;
    notifyListeners();

    // Short simulated transmission delay
    await Future.delayed(const Duration(milliseconds: 600));

    final reading = _simulator.generateReadingForDevice(
      device: device,
      patient: patient,
      simulateElevated: simulateElevated,
    );

    // Feed through reading provider to trigger evaluation and signal generation
    await readingProvider.submitReading(
      patientId: patient.id,
      patientName: patient.name,
      systolic: reading.systolic,
      diastolic: reading.diastolic,
      heartRate: reading.heartRate,
      oxygenSaturation: reading.oxygenSaturation,
      bloodGlucose: reading.bloodGlucose,
      temperature: reading.temperature,
      weight: reading.weight,
      deviceId: device.id,
      source: 'Connected Device (${device.name})',
      plan: plan,
    );

    await _repository.updateDeviceSync(
      deviceId: device.id,
      syncTime: DateTime.now(),
      status: DeviceConnectionStatus.connected,
    );

    _isSyncing = false;
    _syncingDeviceId = null;
    loadDevices();

    return reading;
  }
}
