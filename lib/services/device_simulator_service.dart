import 'dart:math';
import 'package:uuid/uuid.dart';
import '../models/device_model.dart';
import '../models/health_reading_model.dart';
import '../models/patient_model.dart';
import '../core/engine/monitoring_engine.dart';

class DeviceSimulatorService {
  final _random = Random();
  final _uuid = const Uuid();

  /// Generates a realistic reading for the specified paired device
  HealthReadingModel generateReadingForDevice({
    required DeviceModel device,
    required PatientModel patient,
    bool simulateElevated = false,
  }) {
    final now = DateTime.now();

    switch (device.type) {
      case DeviceType.bloodPressure:
        final sys = simulateElevated
            ? (142.0 + _random.nextInt(18))
            : (118.0 + _random.nextInt(16));
        final dia = simulateElevated
            ? (90.0 + _random.nextInt(10))
            : (74.0 + _random.nextInt(12));
        final hr = 68.0 + _random.nextInt(18);

        final eval = MonitoringEngine.evaluateBloodPressure(
          systolic: sys,
          diastolic: dia,
        );

        return HealthReadingModel(
          id: _uuid.v4(),
          patientId: patient.id,
          timestamp: now,
          systolic: sys,
          diastolic: dia,
          heartRate: hr,
          status: eval.status,
          signalTitle: eval.isMeaningfulChange ? eval.title : null,
          signalMessage: eval.isMeaningfulChange ? eval.message : null,
          deltaSummary: eval.deltaSummary,
          deviceId: device.id,
          source: 'Connected Device (${device.name})',
        );

      case DeviceType.glucose:
        final bg = simulateElevated
            ? (185.0 + _random.nextInt(40))
            : (100.0 + _random.nextInt(35));

        final eval = MonitoringEngine.evaluateBloodGlucose(glucose: bg);

        return HealthReadingModel(
          id: _uuid.v4(),
          patientId: patient.id,
          timestamp: now,
          bloodGlucose: bg,
          status: eval.status,
          signalTitle: eval.isMeaningfulChange ? eval.title : null,
          signalMessage: eval.isMeaningfulChange ? eval.message : null,
          deltaSummary: eval.deltaSummary,
          deviceId: device.id,
          source: 'Connected Device (${device.name})',
        );

      case DeviceType.pulseOximeter:
        final spo2 = simulateElevated
            ? (90.0 + _random.nextInt(3))
            : (96.0 + _random.nextInt(4));
        final hr = 70.0 + _random.nextInt(20);

        final eval = MonitoringEngine.evaluateOxygenSaturation(spo2: spo2);

        return HealthReadingModel(
          id: _uuid.v4(),
          patientId: patient.id,
          timestamp: now,
          oxygenSaturation: spo2,
          heartRate: hr,
          status: eval.status,
          signalTitle: eval.isMeaningfulChange ? eval.title : null,
          signalMessage: eval.isMeaningfulChange ? eval.message : null,
          deltaSummary: eval.deltaSummary,
          deviceId: device.id,
          source: 'Connected Device (${device.name})',
        );

      case DeviceType.weightScale:
        const baseWeight = 78.0;
        final delta =
            simulateElevated ? (2.3) : (_random.nextDouble() * 0.6 - 0.3);
        final weight = (baseWeight + delta).clamp(40.0, 200.0);

        final eval = MonitoringEngine.evaluateWeight(
          weight: weight,
          previousWeight: baseWeight,
        );

        return HealthReadingModel(
          id: _uuid.v4(),
          patientId: patient.id,
          timestamp: now,
          weight: weight,
          status: eval.status,
          signalTitle: eval.isMeaningfulChange ? eval.title : null,
          signalMessage: eval.isMeaningfulChange ? eval.message : null,
          deltaSummary: eval.deltaSummary,
          deviceId: device.id,
          source: 'Connected Device (${device.name})',
        );

      case DeviceType.thermometer:
        final temp = simulateElevated ? 38.3 : 36.8;
        final eval = MonitoringEngine.evaluateTemperature(temp: temp);

        return HealthReadingModel(
          id: _uuid.v4(),
          patientId: patient.id,
          timestamp: now,
          temperature: temp,
          status: eval.status,
          signalTitle: eval.isMeaningfulChange ? eval.title : null,
          signalMessage: eval.isMeaningfulChange ? eval.message : null,
          deltaSummary: eval.deltaSummary,
          deviceId: device.id,
          source: 'Connected Device (${device.name})',
        );
    }
  }
}
