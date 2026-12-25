import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../models/device_model.dart';
import '../../models/patient_model.dart';
import '../../providers/device_provider.dart';
import '../../providers/monitoring_plan_provider.dart';
import '../../providers/reading_provider.dart';

class DeviceManagementScreen extends StatelessWidget {
  final PatientModel patient;

  const DeviceManagementScreen({super.key, required this.patient});

  @override
  Widget build(BuildContext context) {
    final deviceProvider = Provider.of<DeviceProvider>(context);
    final readingProvider =
        Provider.of<ReadingProvider>(context, listen: false);
    final planProvider =
        Provider.of<MonitoringPlanProvider>(context, listen: false);
    final plan = planProvider.getPlanForPatient(patient.id);

    final patientDevices = deviceProvider.getDevicesForPatient(patient.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${patient.name} - RPM Devices'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded),
            tooltip: 'Pair New Device',
            onPressed: () => _showPairDeviceDialog(context, patient),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Telemetry Sync Hub Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFBFDBFE), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                  ),
                  child: const Icon(Icons.devices_rounded,
                      color: Color(0xFF2563EB), size: 28),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Paired Medical Telemetry Hardware',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Smart monitors transmit readings over Cellular/Bluetooth directly into RemoteCare monitoring engine.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF475569),
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text(
            'ACTIVE DEVICES (${patientDevices.length})',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 12),

          if (patientDevices.isEmpty)
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFCBD5E1)),
              ),
              child: Column(
                children: [
                  const Icon(Icons.device_unknown_rounded,
                      size: 48, color: Color(0xFF64748B)),
                  const SizedBox(height: 12),
                  const Text(
                    'No RPM Hardware Paired',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Pair a smart blood pressure cuff, continuous glucose monitor, or cellular scale.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showPairDeviceDialog(context, patient),
                    icon: const Icon(Icons.bluetooth_searching_rounded),
                    label: const Text('Pair Device Now', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
            )
          else
            ...patientDevices.map((device) {
              final isSyncing = deviceProvider.isSyncing &&
                  deviceProvider.syncingDeviceId == device.id;

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: device.status.isConnected
                        ? const Color(0xFFCBD5E1)
                        : const Color(0xFFFCD34D),
                    width: 1.2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: Icon(
                            _getDeviceIcon(device.type),
                            color: const Color(0xFF2563EB),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                device.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'SN: ${device.serialNumber}  •  Model: ${device.modelNumber ?? "RPM-STD"}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                        _buildConnectionBadge(device.status),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: Color(0xFFE2E8F0)),
                    const SizedBox(height: 12),

                    // Device Metadata Row
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              device.batteryLevel > 20
                                  ? Icons.battery_charging_full_rounded
                                  : Icons.battery_alert_rounded,
                              size: 16,
                              color: device.batteryLevel > 20
                                  ? const Color(0xFF16A34A)
                                  : const Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${device.batteryLevel}% Battery',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              device.isCellular
                                  ? Icons.signal_cellular_alt_rounded
                                  : Icons.bluetooth_connected_rounded,
                              size: 16,
                              color: const Color(0xFF2563EB),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              device.isCellular ? 'Cellular LTE-M' : 'Bluetooth BLE 5.2',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Synced ${_formatSyncTime(device.lastSync)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                      // Interactive Sync Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: isSyncing
                                  ? null
                                  : () async {
                                      final reading = await deviceProvider
                                          .syncDeviceNow(
                                        device: device,
                                        patient: patient,
                                        readingProvider: readingProvider,
                                        plan: plan,
                                        simulateElevated: false,
                                      );

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Telemetry received: ${reading.summaryText}',
                                            ),
                                            backgroundColor: AppColors.success,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                              icon: isSyncing
                                  ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2),
                                    )
                                  : const Icon(Icons.sync_rounded, size: 16),
                              label: const Text('Sync Now'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: isSyncing
                                  ? null
                                  : () async {
                                      final reading = await deviceProvider
                                          .syncDeviceNow(
                                        device: device,
                                        patient: patient,
                                        readingProvider: readingProvider,
                                        plan: plan,
                                        simulateElevated: true,
                                      );

                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Concerning signal generated: ${reading.summaryText}',
                                            ),
                                            backgroundColor:
                                                AppColors.criticalAlert,
                                            behavior: SnackBarBehavior.floating,
                                          ),
                                        );
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.attentionSurface,
                                foregroundColor: AppColors.attentionDark,
                                elevation: 0,
                              ),
                              icon: const Icon(Icons.warning_amber_rounded,
                                  size: 16),
                              label: const Text('Simulate Spike'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              );
            }),
        ],
      ),
    );
  }

  IconData _getDeviceIcon(DeviceType type) {
    switch (type) {
      case DeviceType.bloodPressure:
        return Icons.favorite_rounded;
      case DeviceType.glucose:
        return Icons.bloodtype_rounded;
      case DeviceType.pulseOximeter:
        return Icons.air_rounded;
      case DeviceType.weightScale:
        return Icons.monitor_weight_rounded;
      case DeviceType.thermometer:
        return Icons.thermostat_rounded;
    }
  }

  Widget _buildConnectionBadge(DeviceConnectionStatus status) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case DeviceConnectionStatus.connected:
      case DeviceConnectionStatus.paired:
        bg = Colors.green.shade50;
        fg = Colors.green.shade800;
        text = 'Online';
        break;
      case DeviceConnectionStatus.syncing:
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade800;
        text = 'Syncing...';
        break;
      case DeviceConnectionStatus.offline:
      case DeviceConnectionStatus.disconnected:
      case DeviceConnectionStatus.error:
        bg = Colors.amber.shade50;
        fg = Colors.amber.shade900;
        text = 'Offline';
        break;
      case DeviceConnectionStatus.stale:
        bg = Colors.deepOrange.shade50;
        fg = Colors.deepOrange.shade800;
        text = 'Data Stale';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  String _formatSyncTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  void _showPairDeviceDialog(BuildContext context, PatientModel patient) {
    final nameCtrl = TextEditingController(text: 'Omron Connect BPM');
    final serialCtrl = TextEditingController(text: 'OMR-5521-BLE');
    DeviceType selectedType = DeviceType.bloodPressure;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Pair New RPM Device'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<DeviceType>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Device Type'),
                items: DeviceType.values
                    .map((t) => DropdownMenuItem(
                          value: t,
                          child: Text(t.displayName),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setDialogState(() {
                      selectedType = v;
                      if (v == DeviceType.bloodPressure) {
                        nameCtrl.text = 'Omron Complete BP & ECG';
                        serialCtrl.text = 'OMR-9012-BLE';
                      } else if (v == DeviceType.glucose) {
                        nameCtrl.text = 'Dexcom G7 Continuous CGM';
                        serialCtrl.text = 'DXG-7711-BLE';
                      } else if (v == DeviceType.pulseOximeter) {
                        nameCtrl.text = 'Masimo MightySat Oximeter';
                        serialCtrl.text = 'MAS-4411-BT';
                      } else if (v == DeviceType.weightScale) {
                        nameCtrl.text = 'Withings Body Pro LTE Scale';
                        serialCtrl.text = 'WTH-8822-CELL';
                      }
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Device Model Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: serialCtrl,
                decoration: const InputDecoration(labelText: 'Serial Number / MAC'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                final devProvider =
                    Provider.of<DeviceProvider>(context, listen: false);
                await devProvider.registerDevice(
                  patientId: patient.id,
                  name: nameCtrl.text.trim(),
                  type: selectedType,
                  modelNumber: 'RPM-STD',
                  serialNumber: serialCtrl.text.trim(),
                  isCellular: selectedType == DeviceType.weightScale,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Paired ${nameCtrl.text} successfully!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Pair & Activate'),
            ),
          ],
        ),
      ),
    ).then((_) {
      nameCtrl.dispose();
      serialCtrl.dispose();
    });
  }
}
