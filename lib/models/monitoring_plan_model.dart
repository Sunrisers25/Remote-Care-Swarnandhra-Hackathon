enum PlanStatus {
  active,
  paused,
}

extension PlanStatusExtension on PlanStatus {
  String get displayName {
    switch (this) {
      case PlanStatus.active:
        return 'Active';
      case PlanStatus.paused:
        return 'Paused';
    }
  }

  bool get isActive => this == PlanStatus.active;
}

class MetricThreshold {
  final String metricName;
  final double lowerLimit;
  final double upperLimit;
  final double? secondaryLowerLimit; // e.g. diastolic lower
  final double? secondaryUpperLimit; // e.g. diastolic upper
  final double? maxDeltaJump;
  final String unit;

  const MetricThreshold({
    required this.metricName,
    required this.lowerLimit,
    required this.upperLimit,
    this.secondaryLowerLimit,
    this.secondaryUpperLimit,
    this.maxDeltaJump,
    required this.unit,
  });

  Map<String, dynamic> toJson() => {
        'metricName': metricName,
        'lowerLimit': lowerLimit,
        'upperLimit': upperLimit,
        'secondaryLowerLimit': secondaryLowerLimit,
        'secondaryUpperLimit': secondaryUpperLimit,
        'maxDeltaJump': maxDeltaJump,
        'unit': unit,
      };

  factory MetricThreshold.fromJson(Map<String, dynamic> json) => MetricThreshold(
        metricName: json['metricName'] as String,
        lowerLimit: (json['lowerLimit'] as num).toDouble(),
        upperLimit: (json['upperLimit'] as num).toDouble(),
        secondaryLowerLimit: (json['secondaryLowerLimit'] as num?)?.toDouble(),
        secondaryUpperLimit: (json['secondaryUpperLimit'] as num?)?.toDouble(),
        maxDeltaJump: (json['maxDeltaJump'] as num?)?.toDouble(),
        unit: json['unit'] as String,
      );

  MetricThreshold copyWith({
    String? metricName,
    double? lowerLimit,
    double? upperLimit,
    double? secondaryLowerLimit,
    double? secondaryUpperLimit,
    double? maxDeltaJump,
    String? unit,
  }) {
    return MetricThreshold(
      metricName: metricName ?? this.metricName,
      lowerLimit: lowerLimit ?? this.lowerLimit,
      upperLimit: upperLimit ?? this.upperLimit,
      secondaryLowerLimit: secondaryLowerLimit ?? this.secondaryLowerLimit,
      secondaryUpperLimit: secondaryUpperLimit ?? this.secondaryUpperLimit,
      maxDeltaJump: maxDeltaJump ?? this.maxDeltaJump,
      unit: unit ?? this.unit,
    );
  }
}

class MonitoringPlanModel {
  final String id;
  final String patientId;
  final String patientName;
  final String programName;
  final String description;
  final List<String> metrics;
  final String frequency; // 'Daily', 'Twice Daily', 'Weekly'
  final Map<String, MetricThreshold> thresholds;
  final List<String> alertRules;
  final PlanStatus status;
  final String assignedClinician;
  final DateTime startDate;
  final DateTime reviewDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  const MonitoringPlanModel({
    required this.id,
    required this.patientId,
    required this.patientName,
    required this.programName,
    required this.description,
    required this.metrics,
    required this.frequency,
    required this.thresholds,
    required this.alertRules,
    this.status = PlanStatus.active,
    required this.assignedClinician,
    required this.startDate,
    required this.reviewDate,
    required this.createdAt,
    required this.updatedAt,
  });

  MonitoringPlanModel copyWith({
    String? id,
    String? patientId,
    String? patientName,
    String? programName,
    String? description,
    List<String>? metrics,
    String? frequency,
    Map<String, MetricThreshold>? thresholds,
    List<String>? alertRules,
    PlanStatus? status,
    String? assignedClinician,
    DateTime? startDate,
    DateTime? reviewDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MonitoringPlanModel(
      id: id ?? this.id,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      programName: programName ?? this.programName,
      description: description ?? this.description,
      metrics: metrics ?? this.metrics,
      frequency: frequency ?? this.frequency,
      thresholds: thresholds ?? this.thresholds,
      alertRules: alertRules ?? this.alertRules,
      status: status ?? this.status,
      assignedClinician: assignedClinician ?? this.assignedClinician,
      startDate: startDate ?? this.startDate,
      reviewDate: reviewDate ?? this.reviewDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'patientName': patientName,
        'programName': programName,
        'description': description,
        'metrics': metrics,
        'frequency': frequency,
        'thresholds': thresholds.map((k, v) => MapEntry(k, v.toJson())),
        'alertRules': alertRules,
        'status': status.name,
        'assignedClinician': assignedClinician,
        'startDate': startDate.toIso8601String(),
        'reviewDate': reviewDate.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory MonitoringPlanModel.fromJson(Map<String, dynamic> json) =>
      MonitoringPlanModel(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        patientName: json['patientName'] as String? ?? 'Patient',
        programName: json['programName'] as String,
        description: json['description'] as String? ?? '',
        metrics: (json['metrics'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            ['Blood Pressure', 'Heart Rate'],
        frequency: json['frequency'] as String? ?? 'Daily',
        thresholds: (json['thresholds'] as Map<String, dynamic>?)?.map(
              (k, v) => MapEntry(
                k,
                MetricThreshold.fromJson(v as Map<String, dynamic>),
              ),
            ) ??
            {},
        alertRules: (json['alertRules'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        status: PlanStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => PlanStatus.active,
        ),
        assignedClinician: json['assignedClinician'] as String? ?? 'Dr. Sarah Chen, MD',
        startDate: DateTime.parse(json['startDate'] as String),
        reviewDate: DateTime.parse(json['reviewDate'] as String),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
