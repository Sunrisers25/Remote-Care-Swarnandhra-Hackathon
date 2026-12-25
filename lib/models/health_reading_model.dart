import '../core/engine/monitoring_engine.dart';

class HealthReadingModel {
  final String id;
  final String patientId;
  final DateTime timestamp;

  // Primary Vitals
  final double? systolic;
  final double? diastolic;
  final double? heartRate;
  final double? oxygenSaturation;
  final double? bloodGlucose;
  final double? temperature;
  final double? weight;

  // Qualitative & Clinical Observation
  final List<String> symptoms;
  final String? medicationAdherence;
  final String? notes;

  // Monitoring Outcome
  final MonitoringStatus status;
  final String? signalTitle;
  final String? signalMessage;
  final String? deltaSummary;

  // Phase 2: Device integration
  final String? deviceId;
  final String source;

  // Phase 3: Ingestion hardening, Idempotency & Replay Protection
  final String? idempotencyKey;
  final DateTime observationTimestamp;
  final DateTime ingestionTimestamp;
  final String? deviceNonce;
  final bool isValidated;

  HealthReadingModel({
    required this.id,
    required this.patientId,
    required this.timestamp,
    this.systolic,
    this.diastolic,
    this.heartRate,
    this.oxygenSaturation,
    this.bloodGlucose,
    this.temperature,
    this.weight,
    this.symptoms = const [],
    this.medicationAdherence,
    this.notes,
    this.status = MonitoringStatus.normal,
    this.signalTitle,
    this.signalMessage,
    this.deltaSummary,
    this.deviceId,
    this.source = 'Manual Entry',
    this.idempotencyKey,
    DateTime? observationTimestamp,
    DateTime? ingestionTimestamp,
    this.deviceNonce,
    this.isValidated = true,
  })  : observationTimestamp = observationTimestamp ?? timestamp,
        ingestionTimestamp = ingestionTimestamp ?? DateTime.now();

  String get summaryText {
    final parts = <String>[];
    if (systolic != null && diastolic != null) {
      parts.add('BP: ${systolic!.round()}/${diastolic!.round()} mmHg');
    }
    if (bloodGlucose != null) {
      parts.add('Glucose: ${bloodGlucose!.round()} mg/dL');
    }
    if (heartRate != null) {
      parts.add('HR: ${heartRate!.round()} BPM');
    }
    if (oxygenSaturation != null) {
      parts.add('SpO2: ${oxygenSaturation!.round()}%');
    }
    if (temperature != null) {
      parts.add('Temp: ${temperature!.toStringAsFixed(1)}°C');
    }
    if (weight != null) {
      parts.add('Weight: ${weight!.toStringAsFixed(1)} kg');
    }
    return parts.isEmpty ? 'General Observation' : parts.join(' • ');
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientId': patientId,
        'timestamp': timestamp.toIso8601String(),
        'systolic': systolic,
        'diastolic': diastolic,
        'heartRate': heartRate,
        'oxygenSaturation': oxygenSaturation,
        'bloodGlucose': bloodGlucose,
        'temperature': temperature,
        'weight': weight,
        'symptoms': symptoms,
        'medicationAdherence': medicationAdherence,
        'notes': notes,
        'status': status.name,
        'signalTitle': signalTitle,
        'signalMessage': signalMessage,
        'deltaSummary': deltaSummary,
        'deviceId': deviceId,
        'source': source,
        'idempotencyKey': idempotencyKey,
        'observationTimestamp': observationTimestamp.toIso8601String(),
        'ingestionTimestamp': ingestionTimestamp.toIso8601String(),
        'deviceNonce': deviceNonce,
        'isValidated': isValidated,
      };

  factory HealthReadingModel.fromJson(Map<String, dynamic> json) =>
      HealthReadingModel(
        id: json['id'] as String,
        patientId: json['patientId'] as String,
        timestamp: DateTime.parse(json['timestamp'] as String),
        systolic: (json['systolic'] as num?)?.toDouble(),
        diastolic: (json['diastolic'] as num?)?.toDouble(),
        heartRate: (json['heartRate'] as num?)?.toDouble(),
        oxygenSaturation: (json['oxygenSaturation'] as num?)?.toDouble(),
        bloodGlucose: (json['bloodGlucose'] as num?)?.toDouble(),
        temperature: (json['temperature'] as num?)?.toDouble(),
        weight: (json['weight'] as num?)?.toDouble(),
        symptoms: (json['symptoms'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [],
        medicationAdherence: json['medicationAdherence'] as String?,
        notes: json['notes'] as String?,
        status: MonitoringStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => MonitoringStatus.normal,
        ),
        signalTitle: json['signalTitle'] as String?,
        signalMessage: json['signalMessage'] as String?,
        deltaSummary: json['deltaSummary'] as String?,
        deviceId: json['deviceId'] as String?,
        source: json['source'] as String? ?? 'Manual Entry',
        idempotencyKey: json['idempotencyKey'] as String?,
        observationTimestamp: json['observationTimestamp'] != null
            ? DateTime.parse(json['observationTimestamp'] as String)
            : null,
        ingestionTimestamp: json['ingestionTimestamp'] != null
            ? DateTime.parse(json['ingestionTimestamp'] as String)
            : null,
        deviceNonce: json['deviceNonce'] as String?,
        isValidated: json['isValidated'] as bool? ?? true,
      );
}
