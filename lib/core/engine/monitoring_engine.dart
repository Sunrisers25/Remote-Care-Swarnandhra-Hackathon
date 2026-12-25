import '../constants/app_strings.dart';
import '../../models/health_reading_model.dart';
import '../../models/monitoring_plan_model.dart';

enum MonitoringStatus {
  normal,
  attention,
  requiresReview,
}

extension MonitoringStatusExtension on MonitoringStatus {
  String get label {
    switch (this) {
      case MonitoringStatus.normal:
        return 'Normal';
      case MonitoringStatus.attention:
        return 'Attention';
      case MonitoringStatus.requiresReview:
        return 'Requires Review';
    }
  }

  String get fullTitle {
    switch (this) {
      case MonitoringStatus.normal:
        return 'NORMAL';
      case MonitoringStatus.attention:
        return 'ATTENTION';
      case MonitoringStatus.requiresReview:
        return 'REQUIRES CLINICAL REVIEW';
    }
  }

  bool get isConcerningOrReview => this == MonitoringStatus.requiresReview;
}

class MonitoringEvaluationResult {
  final MonitoringStatus status;
  final bool isMeaningfulChange;
  final String title;
  final String message;
  final String? deltaSummary;
  final String guidance;
  final String? metricName;
  final String? currentValue;
  final String? previousValue;

  const MonitoringEvaluationResult({
    required this.status,
    required this.isMeaningfulChange,
    required this.title,
    required this.message,
    this.deltaSummary,
    required this.guidance,
    this.metricName,
    this.currentValue,
    this.previousValue,
  });

  factory MonitoringEvaluationResult.normal({
    String? metricName,
    String? currentValue,
    String? previousValue,
    String? deltaSummary,
  }) {
    return MonitoringEvaluationResult(
      status: MonitoringStatus.normal,
      isMeaningfulChange: false,
      title: 'Vitals Within Normal Range',
      message: 'Submitted reading aligns with established monitoring targets.',
      deltaSummary: deltaSummary,
      guidance:
          'Continue routine scheduled monitoring as advised by your care team.',
      metricName: metricName,
      currentValue: currentValue,
      previousValue: previousValue,
    );
  }

  factory MonitoringEvaluationResult.attention({
    required String message,
    String? metricName,
    String? currentValue,
    String? previousValue,
    String? deltaSummary,
    bool isMeaningfulChange = false,
  }) {
    return MonitoringEvaluationResult(
      status: MonitoringStatus.attention,
      isMeaningfulChange: isMeaningfulChange,
      title: 'Attention: Mild Elevation',
      message: message,
      deltaSummary: deltaSummary,
      guidance:
          'Observation noted. Continue scheduled monitoring and report any symptoms.',
      metricName: metricName,
      currentValue: currentValue,
      previousValue: previousValue,
    );
  }

  factory MonitoringEvaluationResult.requiresClinicalReview({
    required String message,
    required String metricName,
    required String currentValue,
    String? previousValue,
    String? deltaSummary,
    bool isMeaningfulChange = true,
  }) {
    return MonitoringEvaluationResult(
      status: MonitoringStatus.requiresReview,
      isMeaningfulChange: isMeaningfulChange,
      title: AppStrings.monitoringSignalDetected,
      message: message,
      deltaSummary: deltaSummary,
      guidance: AppStrings.concerningSignalGuidance,
      metricName: metricName,
      currentValue: currentValue,
      previousValue: previousValue,
    );
  }
}

class MonitoringEngine {
  MonitoringEngine._();

  /// Evaluates Blood Pressure reading against clinical RPM thresholds and previous reading
  static MonitoringEvaluationResult evaluateBloodPressure({
    required double systolic,
    required double diastolic,
    double? previousSystolic,
    double? previousDiastolic,
  }) {
    final currentStr = '${systolic.round()}/${diastolic.round()} mmHg';
    final previousStr = previousSystolic != null && previousDiastolic != null
        ? '${previousSystolic.round()}/${previousDiastolic.round()} mmHg'
        : null;

    String? deltaStr;
    bool meaningfulChange = false;

    if (previousSystolic != null && previousDiastolic != null) {
      final diffSys = (systolic - previousSystolic).round();
      final diffDia = (diastolic - previousDiastolic).round();
      final signSys = diffSys >= 0 ? '+$diffSys' : '$diffSys';
      final signDia = diffDia >= 0 ? '+$diffDia' : '$diffDia';
      deltaStr = '$signSys / $signDia mmHg';

      // Meaningful delta: systolic jump >= 20 or diastolic jump >= 12
      if (diffSys >= 20 || diffDia >= 12) {
        meaningfulChange = true;
      }
    }

    // Clinical RPM thresholds:
    // Stage 2 HTN / High Risk: Systolic >= 140 OR Diastolic >= 90
    // Stage 1 HTN / Attention: Systolic >= 130 OR Diastolic >= 80
    // Hypotension: Systolic < 90 OR Diastolic < 60
    if (systolic >= 140 || diastolic >= 90) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Blood Pressure',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message: meaningfulChange
            ? '${AppStrings.changeDetected}: Blood pressure elevated to $currentStr.'
            : 'Blood pressure $currentStr exceeds standard home monitoring threshold.',
      );
    } else if (systolic < 90 || diastolic < 60) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Blood Pressure',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message:
            'Blood pressure $currentStr falls below lower clinical threshold.',
      );
    } else if (systolic >= 130 || diastolic > 85 || meaningfulChange) {
      return MonitoringEvaluationResult.attention(
        metricName: 'Blood Pressure',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: meaningfulChange,
        message: meaningfulChange
            ? '${AppStrings.changeDetected} ($deltaStr).'
            : 'Blood pressure $currentStr is in the elevated attention range.',
      );
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Blood Pressure',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Evaluates Blood Glucose reading
  static MonitoringEvaluationResult evaluateBloodGlucose({
    required double glucose,
    double? previousGlucose,
  }) {
    final currentStr = '${glucose.round()} mg/dL';
    final previousStr =
        previousGlucose != null ? '${previousGlucose.round()} mg/dL' : null;

    String? deltaStr;
    bool meaningfulChange = false;

    if (previousGlucose != null) {
      final diff = (glucose - previousGlucose).round();
      final sign = diff >= 0 ? '+$diff' : '$diff';
      deltaStr = '$sign mg/dL';
      if (diff.abs() >= 40) {
        meaningfulChange = true;
      }
    }

    // Hypoglycemia (< 70) or Hyperglycemia (>= 180)
    if (glucose >= 180 || glucose < 70) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Blood Glucose',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message: glucose < 70
            ? 'Blood glucose ($currentStr) is significantly low.'
            : '${AppStrings.changeDetected}: Blood glucose elevated to $currentStr.',
      );
    } else if (glucose >= 140 || meaningfulChange) {
      return MonitoringEvaluationResult.attention(
        metricName: 'Blood Glucose',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: meaningfulChange,
        message: 'Blood glucose $currentStr is in the attention range.',
      );
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Blood Glucose',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Evaluates Heart Rate reading
  static MonitoringEvaluationResult evaluateHeartRate({
    required double hr,
    double? previousHr,
  }) {
    final currentStr = '${hr.round()} BPM';
    final previousStr = previousHr != null ? '${previousHr.round()} BPM' : null;

    String? deltaStr;
    bool meaningfulChange = false;

    if (previousHr != null) {
      final diff = (hr - previousHr).round();
      final sign = diff >= 0 ? '+$diff' : '$diff';
      deltaStr = '$sign BPM';
      if (diff.abs() >= 25) {
        meaningfulChange = true;
      }
    }

    // Bradycardia (< 50) or Tachycardia (> 110)
    if (hr > 110 || hr < 50) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Heart Rate',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message: hr > 110
            ? 'Heart rate ($currentStr) is elevated above resting target.'
            : 'Heart rate ($currentStr) is below resting threshold.',
      );
    } else if (hr > 100 || hr < 55 || meaningfulChange) {
      return MonitoringEvaluationResult.attention(
        metricName: 'Heart Rate',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: meaningfulChange,
        message: 'Heart rate $currentStr warrants close observation.',
      );
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Heart Rate',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Evaluates Oxygen Saturation (SpO2)
  static MonitoringEvaluationResult evaluateOxygenSaturation({
    required double spo2,
    double? previousSpo2,
  }) {
    final currentStr = '${spo2.round()}%';
    final previousStr =
        previousSpo2 != null ? '${previousSpo2.round()}%' : null;

    String? deltaStr;
    bool meaningfulChange = false;

    if (previousSpo2 != null) {
      final diff = (spo2 - previousSpo2).round();
      final sign = diff >= 0 ? '+$diff' : '$diff';
      deltaStr = '$sign%';
      if (diff <= -3) {
        meaningfulChange = true;
      }
    }

    // SpO2 < 92% requires immediate review, 92-94% is attention
    if (spo2 < 92) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Oxygen Saturation',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message:
            'Oxygen saturation ($currentStr) is below safe monitoring range.',
      );
    } else if (spo2 <= 94 || meaningfulChange) {
      return MonitoringEvaluationResult.attention(
        metricName: 'Oxygen Saturation',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: meaningfulChange,
        message: 'Oxygen saturation $currentStr is in the attention range.',
      );
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Oxygen Saturation',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Evaluates Body Temperature
  static MonitoringEvaluationResult evaluateTemperature({
    required double temp,
    double? previousTemp,
  }) {
    final currentStr = '${temp.toStringAsFixed(1)}°C';
    final previousStr =
        previousTemp != null ? '${previousTemp.toStringAsFixed(1)}°C' : null;

    String? deltaStr;
    bool meaningfulChange = false;

    if (previousTemp != null) {
      final diff = temp - previousTemp;
      final sign =
          diff >= 0 ? '+${diff.toStringAsFixed(1)}' : diff.toStringAsFixed(1);
      deltaStr = '$sign°C';
      if (diff.abs() >= 1.2) {
        meaningfulChange = true;
      }
    }

    // Fever: >= 38.0°C (100.4°F)
    if (temp >= 38.0) {
      return MonitoringEvaluationResult.requiresClinicalReview(
        metricName: 'Temperature',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: true,
        message: 'Elevated body temperature detected ($currentStr).',
      );
    } else if (temp >= 37.5 || meaningfulChange) {
      return MonitoringEvaluationResult.attention(
        metricName: 'Temperature',
        currentValue: currentStr,
        previousValue: previousStr,
        deltaSummary: deltaStr,
        isMeaningfulChange: meaningfulChange,
        message: 'Low-grade temperature rise observed ($currentStr).',
      );
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Temperature',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Evaluates Weight (focuses on meaningful rapid change e.g. fluid retention in CHF)
  static MonitoringEvaluationResult evaluateWeight({
    required double weight,
    double? previousWeight,
  }) {
    final currentStr = '${weight.toStringAsFixed(1)} kg';
    final previousStr =
        previousWeight != null ? '${previousWeight.toStringAsFixed(1)} kg' : null;

    String? deltaStr;

    if (previousWeight != null) {
      final diff = weight - previousWeight;
      final sign =
          diff >= 0 ? '+${diff.toStringAsFixed(1)}' : diff.toStringAsFixed(1);
      deltaStr = '$sign kg';
      // Rapid weight gain >= 2.0 kg is a concerning signal in heart failure
      if (diff >= 2.0) {
        return MonitoringEvaluationResult.requiresClinicalReview(
          metricName: 'Weight',
          currentValue: currentStr,
          previousValue: previousStr,
          deltaSummary: deltaStr,
          isMeaningfulChange: true,
          message:
              '${AppStrings.changeDetected}: Rapid weight change ($deltaStr).',
        );
      } else if (diff.abs() >= 1.2) {
        return MonitoringEvaluationResult.attention(
          metricName: 'Weight',
          currentValue: currentStr,
          previousValue: previousStr,
          deltaSummary: deltaStr,
          isMeaningfulChange: true,
          message: 'Noticeable weight change of $deltaStr observed.',
        );
      }
    }

    return MonitoringEvaluationResult.normal(
      metricName: 'Weight',
      currentValue: currentStr,
      previousValue: previousStr,
      deltaSummary: deltaStr,
    );
  }

  /// Phase 2: Evaluates a full HealthReadingModel against an optional personalized MonitoringPlanModel
  static MonitoringEvaluationResult evaluateWithPlan({
    required HealthReadingModel reading,
    HealthReadingModel? previousReading,
    MonitoringPlanModel? plan,
  }) {
    final results = <MonitoringEvaluationResult>[];

    // Evaluate Blood Pressure
    if (reading.systolic != null && reading.diastolic != null) {
      final bpThreshold = plan?.thresholds['Blood Pressure'];
      if (bpThreshold != null) {
        final sys = reading.systolic!;
        final dia = reading.diastolic!;
        final currentStr = '${sys.round()}/${dia.round()} mmHg';
        final prevStr = previousReading?.systolic != null &&
                previousReading?.diastolic != null
            ? '${previousReading!.systolic!.round()}/${previousReading.diastolic!.round()} mmHg'
            : null;

        String? deltaStr;
        bool spikeDetected = false;
        if (previousReading?.systolic != null) {
          final diff = (sys - previousReading!.systolic!).round();
          final sign = diff >= 0 ? '+$diff' : '$diff';
          deltaStr = '$sign mmHg systolic';
          if (bpThreshold.maxDeltaJump != null &&
              diff.abs() >= bpThreshold.maxDeltaJump!) {
            spikeDetected = true;
          }
        }

        final secUpper = bpThreshold.secondaryUpperLimit ?? 90;
        final secLower = bpThreshold.secondaryLowerLimit ?? 60;

        if (sys >= bpThreshold.upperLimit || dia >= secUpper) {
          results.add(MonitoringEvaluationResult.requiresClinicalReview(
            message:
                'Blood pressure ($currentStr) exceeds personalized care plan ceiling (${bpThreshold.upperLimit.round()}/${secUpper.round()} mmHg).',
            metricName: 'Blood Pressure',
            currentValue: currentStr,
            previousValue: prevStr,
            deltaSummary: deltaStr,
            isMeaningfulChange: true,
          ));
        } else if (sys <= bpThreshold.lowerLimit || dia <= secLower) {
          results.add(MonitoringEvaluationResult.requiresClinicalReview(
            message:
                'Blood pressure ($currentStr) falls below personalized care plan floor (${bpThreshold.lowerLimit.round()}/${secLower.round()} mmHg).',
            metricName: 'Blood Pressure',
            currentValue: currentStr,
            previousValue: prevStr,
            deltaSummary: deltaStr,
            isMeaningfulChange: true,
          ));
        } else if (spikeDetected) {
          results.add(MonitoringEvaluationResult.attention(
            message:
                'Rapid BP change ($deltaStr) triggered care plan stability alert.',
            metricName: 'Blood Pressure',
            currentValue: currentStr,
            previousValue: prevStr,
            deltaSummary: deltaStr,
            isMeaningfulChange: true,
          ));
        } else {
          results.add(MonitoringEvaluationResult.normal(
            metricName: 'Blood Pressure',
            currentValue: currentStr,
            previousValue: prevStr,
            deltaSummary: deltaStr,
          ));
        }
      } else {
        results.add(evaluateBloodPressure(
          systolic: reading.systolic!,
          diastolic: reading.diastolic!,
          previousSystolic: previousReading?.systolic,
          previousDiastolic: previousReading?.diastolic,
        ));
      }
    }

    // Evaluate Blood Glucose
    if (reading.bloodGlucose != null) {
      final bgThreshold = plan?.thresholds['Blood Glucose'];
      if (bgThreshold != null) {
        final glucose = reading.bloodGlucose!;
        final currentStr = '${glucose.round()} mg/dL';
        final prevStr = previousReading?.bloodGlucose != null
            ? '${previousReading!.bloodGlucose!.round()} mg/dL'
            : null;

        if (glucose >= bgThreshold.upperLimit ||
            glucose <= bgThreshold.lowerLimit) {
          results.add(MonitoringEvaluationResult.requiresClinicalReview(
            message: glucose <= bgThreshold.lowerLimit
                ? 'Blood glucose ($currentStr) is below care plan threshold (${bgThreshold.lowerLimit.round()} mg/dL).'
                : 'Blood glucose ($currentStr) exceeds care plan target ceiling (${bgThreshold.upperLimit.round()} mg/dL).',
            metricName: 'Blood Glucose',
            currentValue: currentStr,
            previousValue: prevStr,
            isMeaningfulChange: true,
          ));
        } else {
          results.add(MonitoringEvaluationResult.normal(
            metricName: 'Blood Glucose',
            currentValue: currentStr,
            previousValue: prevStr,
          ));
        }
      } else {
        results.add(evaluateBloodGlucose(
          glucose: reading.bloodGlucose!,
          previousGlucose: previousReading?.bloodGlucose,
        ));
      }
    }

    // Evaluate Oxygen Saturation
    if (reading.oxygenSaturation != null) {
      final oxThreshold = plan?.thresholds['Oxygen Saturation'];
      if (oxThreshold != null) {
        final spo2 = reading.oxygenSaturation!;
        final currentStr = '${spo2.round()}%';
        if (spo2 < oxThreshold.lowerLimit) {
          results.add(MonitoringEvaluationResult.requiresClinicalReview(
            message:
                'SpO2 ($currentStr) is below care plan safety target (${oxThreshold.lowerLimit.round()}%).',
            metricName: 'Oxygen Saturation',
            currentValue: currentStr,
            isMeaningfulChange: true,
          ));
        } else {
          results.add(MonitoringEvaluationResult.normal(
            metricName: 'Oxygen Saturation',
            currentValue: currentStr,
          ));
        }
      } else {
        results.add(evaluateOxygenSaturation(
          spo2: reading.oxygenSaturation!,
          previousSpo2: previousReading?.oxygenSaturation,
        ));
      }
    }

    // Evaluate Heart Rate
    if (reading.heartRate != null) {
      results.add(evaluateHeartRate(
        hr: reading.heartRate!,
        previousHr: previousReading?.heartRate,
      ));
    }

    // Evaluate Temperature
    if (reading.temperature != null) {
      results.add(evaluateTemperature(
        temp: reading.temperature!,
        previousTemp: previousReading?.temperature,
      ));
    }

    // Evaluate Weight
    if (reading.weight != null) {
      results.add(evaluateWeight(
        weight: reading.weight!,
        previousWeight: previousReading?.weight,
      ));
    }

    // If no specific metric was supplied
    if (results.isEmpty) {
      return MonitoringEvaluationResult.normal();
    }

    // Return most severe outcome
    final review = results
        .where((r) => r.status == MonitoringStatus.requiresReview)
        .firstOrNull;
    if (review != null) return review;

    final attention =
        results.where((r) => r.status == MonitoringStatus.attention).firstOrNull;
    if (attention != null) return attention;

    return results.first;
  }
}
