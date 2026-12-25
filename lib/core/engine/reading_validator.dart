class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult({required this.isValid, this.errorMessage});

  factory ValidationResult.success() => const ValidationResult(isValid: true);
  factory ValidationResult.error(String message) =>
      ValidationResult(isValid: false, errorMessage: message);
}

class ReadingValidator {
  ReadingValidator._();

  static ValidationResult validateBloodPressure({
    required String systolicStr,
    required String diastolicStr,
  }) {
    if (systolicStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a systolic blood pressure value.');
    }
    if (diastolicStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a diastolic blood pressure value.');
    }

    final systolic = double.tryParse(systolicStr.trim());
    final diastolic = double.tryParse(diastolicStr.trim());

    if (systolic == null) {
      return ValidationResult.error('Systolic blood pressure must be a valid number.');
    }
    if (diastolic == null) {
      return ValidationResult.error('Diastolic blood pressure must be a valid number.');
    }

    if (systolic < 50 || systolic > 260) {
      return ValidationResult.error(
          'Systolic value ($systolic) is outside physiologically possible range (50–260 mmHg).');
    }
    if (diastolic < 30 || diastolic > 150) {
      return ValidationResult.error(
          'Diastolic value ($diastolic) is outside physiologically possible range (30–150 mmHg).');
    }
    if (diastolic >= systolic) {
      return ValidationResult.error(
          'Diastolic value must be lower than systolic value.');
    }

    return ValidationResult.success();
  }

  static ValidationResult validateHeartRate(String hrStr) {
    if (hrStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a heart rate value.');
    }
    final hr = double.tryParse(hrStr.trim());
    if (hr == null) {
      return ValidationResult.error('Heart rate must be a valid number.');
    }
    if (hr < 30 || hr > 220) {
      return ValidationResult.error(
          'Heart rate ($hr BPM) is outside normal physiological limits (30–220 BPM).');
    }
    return ValidationResult.success();
  }

  static ValidationResult validateOxygenSaturation(String spo2Str) {
    if (spo2Str.trim().isEmpty) {
      return ValidationResult.error('Please enter an oxygen saturation value.');
    }
    final spo2 = double.tryParse(spo2Str.trim());
    if (spo2 == null) {
      return ValidationResult.error('Oxygen saturation must be a valid number.');
    }
    if (spo2 < 70 || spo2 > 100) {
      return ValidationResult.error(
          'Oxygen saturation ($spo2%) must be between 70% and 100%.');
    }
    return ValidationResult.success();
  }

  static ValidationResult validateBloodGlucose(String glucoseStr) {
    if (glucoseStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a blood glucose value.');
    }
    final glucose = double.tryParse(glucoseStr.trim());
    if (glucose == null) {
      return ValidationResult.error('Blood glucose must be a valid number.');
    }
    if (glucose < 30 || glucose > 500) {
      return ValidationResult.error(
          'Blood glucose ($glucose mg/dL) is outside measurable limits (30–500 mg/dL).');
    }
    return ValidationResult.success();
  }

  static ValidationResult validateTemperature(String tempStr, {bool isCelsius = true}) {
    if (tempStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a body temperature value.');
    }
    final temp = double.tryParse(tempStr.trim());
    if (temp == null) {
      return ValidationResult.error('Temperature must be a valid number.');
    }
    if (isCelsius) {
      if (temp < 34.0 || temp > 42.5) {
        return ValidationResult.error(
            'Body temperature ($temp°C) is outside physiological limits (34.0–42.5°C).');
      }
    } else {
      if (temp < 93.2 || temp > 108.5) {
        return ValidationResult.error(
            'Body temperature ($temp°F) is outside physiological limits (93.2–108.5°F).');
      }
    }
    return ValidationResult.success();
  }

  static ValidationResult validateWeight(String weightStr) {
    if (weightStr.trim().isEmpty) {
      return ValidationResult.error('Please enter a weight measurement.');
    }
    final weight = double.tryParse(weightStr.trim());
    if (weight == null) {
      return ValidationResult.error('Weight must be a valid number.');
    }
    if (weight < 20 || weight > 300) {
      return ValidationResult.error(
          'Weight ($weight kg) must be between 20 kg and 300 kg.');
    }
    return ValidationResult.success();
  }
}
