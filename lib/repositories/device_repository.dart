import '../models/device_model.dart';
import '../services/storage_service.dart';

class DeviceRepository {
  final StorageService _storage;

  DeviceRepository(this._storage);

  List<DeviceModel> getAllDevices() {
    return _storage.getDevices();
  }

  List<DeviceModel> getDevicesForPatient(String patientId) {
    final list = _storage.getDevices();
    return list.where((d) => d.patientId == patientId).toList();
  }

  DeviceModel? getDeviceById(String deviceId) {
    final list = _storage.getDevices();
    try {
      return list.firstWhere((d) => d.id == deviceId);
    } catch (_) {
      return null;
    }
  }

  Future<void> registerDevice(DeviceModel device) async {
    final list = _storage.getDevices();
    list.insert(0, device);
    await _storage.saveDevices(list);
  }

  Future<void> updateDeviceSync({
    required String deviceId,
    required DateTime syncTime,
    int? batteryLevel,
    DeviceConnectionStatus status = DeviceConnectionStatus.connected,
  }) async {
    final list = _storage.getDevices();
    final index = list.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      final existing = list[index];
      list[index] = existing.copyWith(
        lastSync: syncTime,
        status: status,
        batteryLevel: batteryLevel ?? existing.batteryLevel,
      );
      await _storage.saveDevices(list);
    }
  }

  Future<void> updateDeviceStatus(String deviceId, DeviceConnectionStatus status) async {
    final list = _storage.getDevices();
    final index = list.indexWhere((d) => d.id == deviceId);
    if (index != -1) {
      list[index] = list[index].copyWith(status: status);
      await _storage.saveDevices(list);
    }
  }
}
