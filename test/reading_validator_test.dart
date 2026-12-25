import 'package:flutter_test/flutter_test.dart';
import 'package:remotecare/core/engine/reading_validator.dart';

void main() {
  group('ReadingValidator Physiological Bounds & Input Sanitization Tests', () {
    test('Rejects empty blood pressure inputs', () {
      final res1 = ReadingValidator.validateBloodPressure(systolicStr: '', diastolicStr: '80');
      expect(res1.isValid, isFalse);
      expect(res1.errorMessage, contains('systolic blood pressure'));

      final res2 = ReadingValidator.validateBloodPressure(systolicStr: '120', diastolicStr: '');
      expect(res2.isValid, isFalse);
      expect(res2.errorMessage, contains('diastolic blood pressure'));
    });

    test('Rejects non-numeric text in blood pressure', () {
      final res = ReadingValidator.validateBloodPressure(systolicStr: 'abc', diastolicStr: 'xyz');
      expect(res.isValid, isFalse);
      expect(res.errorMessage, contains('valid number'));
    });

    test('Rejects impossible blood pressure values', () {
      // Systolic > 260
      final res1 = ReadingValidator.validateBloodPressure(systolicStr: '300', diastolicStr: '80');
      expect(res1.isValid, isFalse);
      expect(res1.errorMessage, contains('physiologically possible'));

      // Systolic < 50
      final res2 = ReadingValidator.validateBloodPressure(systolicStr: '40', diastolicStr: '30');
      expect(res2.isValid, isFalse);

      // Diastolic >= Systolic
      final res3 = ReadingValidator.validateBloodPressure(systolicStr: '120', diastolicStr: '130');
      expect(res3.isValid, isFalse);
      expect(res3.errorMessage, contains('lower than systolic'));
    });

    test('Accepts valid blood pressure readings', () {
      final res = ReadingValidator.validateBloodPressure(systolicStr: '150', diastolicStr: '95');
      expect(res.isValid, isTrue);
      expect(res.errorMessage, isNull);
    });

    test('Rejects impossible heart rate values', () {
      expect(ReadingValidator.validateHeartRate('15').isValid, isFalse);
      expect(ReadingValidator.validateHeartRate('250').isValid, isFalse);
      expect(ReadingValidator.validateHeartRate('72').isValid, isTrue);
    });

    test('Rejects impossible oxygen saturation values', () {
      expect(ReadingValidator.validateOxygenSaturation('65').isValid, isFalse);
      expect(ReadingValidator.validateOxygenSaturation('105').isValid, isFalse);
      expect(ReadingValidator.validateOxygenSaturation('98').isValid, isTrue);
    });

    test('Rejects impossible blood glucose values', () {
      expect(ReadingValidator.validateBloodGlucose('10').isValid, isFalse);
      expect(ReadingValidator.validateBloodGlucose('600').isValid, isFalse);
      expect(ReadingValidator.validateBloodGlucose('105').isValid, isTrue);
    });

    test('Rejects impossible body temperature values', () {
      expect(ReadingValidator.validateTemperature('30.0').isValid, isFalse);
      expect(ReadingValidator.validateTemperature('45.0').isValid, isFalse);
      expect(ReadingValidator.validateTemperature('36.7').isValid, isTrue);
    });

    test('Rejects impossible body weight values', () {
      expect(ReadingValidator.validateWeight('10').isValid, isFalse);
      expect(ReadingValidator.validateWeight('450').isValid, isFalse);
      expect(ReadingValidator.validateWeight('68.4').isValid, isTrue);
    });
  });
}
