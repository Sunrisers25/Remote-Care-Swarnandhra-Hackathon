import 'package:flutter_test/flutter_test.dart';
import 'package:remotecare/core/constants/app_strings.dart';
import 'package:remotecare/core/engine/monitoring_engine.dart';

void main() {
  group('MonitoringEngine Clinical Logic & Safety Tests', () {
    test('Normal blood pressure produces normal status without alerts', () {
      final result = MonitoringEngine.evaluateBloodPressure(
        systolic: 120,
        diastolic: 80,
      );

      expect(result.status, MonitoringStatus.normal);
      expect(result.isMeaningfulChange, isFalse);
      expect(result.message, contains('established monitoring targets'));
    });

    test('Stage 2 Hypertension (150/95) triggers REQUIRES CLINICAL REVIEW', () {
      final result = MonitoringEngine.evaluateBloodPressure(
        systolic: 150,
        diastolic: 95,
        previousSystolic: 122,
        previousDiastolic: 80,
      );

      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
      expect(result.deltaSummary, contains('+28 / +15 mmHg'));
      expect(result.title, AppStrings.monitoringSignalDetected);
      expect(result.guidance, AppStrings.concerningSignalGuidance);
    });

    test('Meaningful change delta jump flags status correctly', () {
      final result = MonitoringEngine.evaluateBloodPressure(
        systolic: 135,
        diastolic: 88,
        previousSystolic: 110,
        previousDiastolic: 70,
      );

      expect(result.isMeaningfulChange, isTrue);
      expect(result.deltaSummary, contains('+25 / +18 mmHg'));
    });

    test('Hypoglycemia (<70 mg/dL) triggers REQUIRES CLINICAL REVIEW', () {
      final result = MonitoringEngine.evaluateBloodGlucose(glucose: 58);
      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.message, contains('significantly low'));
    });

    test('Hyperglycemia (>=180 mg/dL) triggers REQUIRES CLINICAL REVIEW', () {
      final result = MonitoringEngine.evaluateBloodGlucose(
        glucose: 210,
        previousGlucose: 140,
      );
      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
    });

    test('Severe hypoxia (SpO2 <92%) triggers REQUIRES CLINICAL REVIEW', () {
      final result = MonitoringEngine.evaluateOxygenSaturation(
        spo2: 89,
        previousSpo2: 95,
      );
      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
      expect(result.deltaSummary, contains('-6%'));
    });

    test('Mild elevation in SpO2 (93%) returns ATTENTION status', () {
      final result = MonitoringEngine.evaluateOxygenSaturation(spo2: 93);
      expect(result.status, MonitoringStatus.attention);
    });

    test('Fever (>=38.0°C) triggers REQUIRES CLINICAL REVIEW', () {
      final result = MonitoringEngine.evaluateTemperature(
        temp: 38.4,
        previousTemp: 36.8,
      );
      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
    });

    test('Rapid weight gain (>=2.0 kg) flags meaningful fluid retention signal', () {
      final result = MonitoringEngine.evaluateWeight(
        weight: 70.5,
        previousWeight: 68.0,
      );
      expect(result.status, MonitoringStatus.requiresReview);
      expect(result.isMeaningfulChange, isTrue);
      expect(result.deltaSummary, contains('+2.5 kg'));
    });

    test('Strict Regulatory Compliance: Wording contains no autonomous diagnosis', () {
      final result = MonitoringEngine.evaluateBloodPressure(
        systolic: 160,
        diastolic: 100,
        previousSystolic: 120,
        previousDiastolic: 80,
      );

      final fullText = '${result.title} ${result.message} ${result.guidance}'.toLowerCase();

      // Prohibited diagnostic assertions
      expect(fullText.contains('disease detected'), isFalse);
      expect(fullText.contains('diagnosis confirmed'), isFalse);
      expect(fullText.contains('treatment prescribed'), isFalse);

      // Required clinical monitoring phrases
      expect(result.title, contains('Monitoring Signal'));
      expect(result.guidance, contains('healthcare team'));
    });
  });
}
