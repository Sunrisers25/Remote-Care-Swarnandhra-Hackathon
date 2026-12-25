enum DeviceType {
  bloodPressure,
  glucose,
  pulseOximeter,
  weightScale,
  thermometer,
}

extension DeviceTypeExtension on DeviceType {
  String get displayName {
    switch (this) {
      case DeviceType.bloodPressure:
        return 'Smart Blood Pressure Monitor';
      case DeviceType.glucose:
        return 'Continuous Glucose Monitor';
      case DeviceType.pulseOximeter:
        return 'Pulse Oximeter';
      case DeviceType.weightScale:
        return 'Smart Weight Scale';
      case DeviceType.thermometer:
        return 'Smart Thermometer';
    }
  }

  String get defaultUnit {
    switch (this) {
      case DeviceType.bloodPressure:
        return 'mmHg';
      case DeviceType.glucose:
        return 'mg/dL';
      case DeviceType.pulseOximeter:
        return '%';
      case DeviceType.weightScale:
        return 'kg';
      case DeviceType.thermometer:
        return '°C';
    }
  }
}

enum DeviceConnectionStatus {
  connected,
  disconnected,
  paired,
  offline,
  syncing,
  error,
  stale,
}

extension DeviceConnectionStatusExtension on DeviceConnectionStatus {
  String get displayName {
    switch (this) {
      case DeviceConnectionStatus.connected:
        return 'Connected';
      case DeviceConnectionStatus.disconnected:
        return 'Disconnected';
      case DeviceConnectionStatus.paired:
        return 'Paired';
      case DeviceConnectionStatus.offline:
        return 'Offline';
      case DeviceConnectionStatus.syncing:
        return 'Syncing...';
      case DeviceConnectionStatus.error:
        return 'Sync Error';
      case DeviceConnectionStatus.stale:
        return 'Data Stale / Inactive';
    }
  }

  bool get isConnected =>
      this == DeviceConnectionStatus.connected ||
      this == DeviceConnectionStatus.paired;
  bool get isSyncing => this == DeviceConnectionStatus.syncing;
  bool get isStale => this == DeviceConnectionStatus.stale;
}

class DeviceModel {
  final String id;
  final String name;
  final DeviceType type;
  final String patientId;
  final String patientName;
  final DeviceConnectionStatus status;
  final DateTime lastSync;
  final int batteryLevel; // 0 to 100
  final String latestReadingSummary;
  final String serialNumber;
  final String? modelNumber;
  final bool isCellular;
  final DateTime? registeredAt;

  // Phase 3 Extensions
  final String? deviceToken;
  final DateTime? lastSuccessfulSync;
  final String firmwareVersion;

  const DeviceModel({
    required this.id,
    required this.name,
    required this.type,
    required this.patientId,
    this.patientName = 'Patient',
    this.status = DeviceConnectionStatus.connected,
    required this.lastSync,
    this.batteryLevel = 90,
    this.latestReadingSummary = '',
    required this.serialNumber,
    this.modelNumber,
    this.isCellular = false,
    this.registeredAt,
    this.deviceToken,
    this.lastSuccessfulSync,
    this.firmwareVersion = 'v2.4.1-prod',
  });

  DeviceConnectionStatus get connectionStatus => status;

  DeviceModel copyWith({
    String? id,
    String? name,
    DeviceType? type,
    String? patientId,
    String? patientName,
    DeviceConnectionStatus? status,
    DateTime? lastSync,
    int? batteryLevel,
    String? latestReadingSummary,
    String? serialNumber,
    String? modelNumber,
    bool? isCellular,
    DateTime? registeredAt,
    String? deviceToken,
    DateTime? lastSuccessfulSync,
    String? firmwareVersion,
  }) {
    return DeviceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      status: status ?? this.status,
      lastSync: lastSync ?? this.lastSync,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      latestReadingSummary: latestReadingSummary ?? this.latestReadingSummary,
      serialNumber: serialNumber ?? this.serialNumber,
      modelNumber: modelNumber ?? this.modelNumber,
      isCellular: isCellular ?? this.isCellular,
      registeredAt: registeredAt ?? this.registeredAt,
      deviceToken: deviceToken ?? this.deviceToken,
      lastSuccessfulSync: lastSuccessfulSync ?? this.lastSuccessfulSync,
      firmwareVersion: firmwareVersion ?? this.firmwareVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'patientId': patientId,
        'patientName': patientName,
        'status': status.name,
        'lastSync': lastSync.toIso8601String(),
        'batteryLevel': batteryLevel,
        'latestReadingSummary': latestReadingSummary,
        'serialNumber': serialNumber,
        'modelNumber': modelNumber,
        'isCellular': isCellular,
        'registeredAt': registeredAt?.toIso8601String(),
        'deviceToken': deviceToken,
        'lastSuccessfulSync': lastSuccessfulSync?.toIso8601String(),
        'firmwareVersion': firmwareVersion,
      };

  factory DeviceModel.fromJson(Map<String, dynamic> json) => DeviceModel(
        id: json['id'] as String,
        name: json['name'] as String,
        type: DeviceType.values.firstWhere(
          (e) => e.name == json['type'],
          orElse: () => DeviceType.bloodPressure,
        ),
        patientId: json['patientId'] as String,
        patientName: json['patientName'] as String? ?? 'Patient',
        status: DeviceConnectionStatus.values.firstWhere(
          (e) => e.name == (json['status'] ?? json['connectionStatus']),
          orElse: () => DeviceConnectionStatus.connected,
        ),
        lastSync: DateTime.parse(json['lastSync'] as String),
        batteryLevel: json['batteryLevel'] as int? ?? 85,
        latestReadingSummary: json['latestReadingSummary'] as String? ?? '',
        serialNumber: json['serialNumber'] as String? ?? 'SN-UNKNOWN',
        modelNumber: json['modelNumber'] as String?,
        isCellular: json['isCellular'] as bool? ?? false,
        registeredAt: json['registeredAt'] != null
            ? DateTime.parse(json['registeredAt'] as String)
            : null,
        deviceToken: json['deviceToken'] as String?,
        lastSuccessfulSync: json['lastSuccessfulSync'] != null
            ? DateTime.parse(json['lastSuccessfulSync'] as String)
            : null,
        firmwareVersion:
            json['firmwareVersion'] as String? ?? 'v2.4.1-prod',
      );
}
