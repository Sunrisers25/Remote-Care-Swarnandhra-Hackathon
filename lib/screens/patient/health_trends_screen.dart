import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/patient_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/reading_provider.dart';
import '../../widgets/health/trend_line_chart.dart';

class HealthTrendsScreen extends StatefulWidget {
  final String? initialMetric;
  final PatientModel? patient;

  const HealthTrendsScreen({super.key, this.initialMetric, this.patient});

  @override
  State<HealthTrendsScreen> createState() => _HealthTrendsScreenState();
}

class _HealthTrendsScreenState extends State<HealthTrendsScreen> {
  late String _selectedMetric;
  int _selectedDays = 7; // 7, 14, 30, or 90

  final List<String> _metrics = [
    'Blood Pressure',
    'Heart Rate',
    'SpO2',
    'Blood Glucose',
    'Weight',
    'Temperature',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMetric = widget.initialMetric ?? 'Blood Pressure';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final readingProvider = context.watch<ReadingProvider>();
    final patientId = widget.patient?.id ?? auth.currentUser?.linkedPatientId ?? 'p_alex';

    final allReadings = readingProvider.getReadingsForPatient(patientId);

    // Extract series and stats based on selected metric
    final primarySpots = <FlSpot>[];
    final secondarySpots = <FlSpot>[];
    final dateLabels = <String>[];
    String unit = '';
    double minY = 40;
    double maxY = 180;
    String latestStr = '--';
    String prevStr = '--';
    String avgStr = '--';
    String changeStr = 'No change';

    if (_selectedMetric == 'Blood Pressure') {
      unit = 'mmHg';
      minY = 60;
      maxY = 170;

      final bpReadings = allReadings.where((r) => r.systolic != null).toList().reversed.toList();
      for (int i = 0; i < bpReadings.length; i++) {
        final r = bpReadings[i];
        primarySpots.add(FlSpot(i.toDouble(), r.systolic!));
        if (r.diastolic != null) {
          secondarySpots.add(FlSpot(i.toDouble(), r.diastolic!));
        }
        dateLabels.add(DateFormatter.formatShortDate(r.timestamp));
      }

      if (bpReadings.isNotEmpty) {
        final latest = bpReadings.last;
        latestStr = '${latest.systolic?.round()}/${latest.diastolic?.round()}';
        if (bpReadings.length > 1) {
          final prev = bpReadings[bpReadings.length - 2];
          prevStr = '${prev.systolic?.round()}/${prev.diastolic?.round()}';
          final diffSys = (latest.systolic! - prev.systolic!).round();
          final diffDia = ((latest.diastolic ?? 0) - (prev.diastolic ?? 0)).round();
          changeStr = '${diffSys >= 0 ? "+$diffSys" : "$diffSys"}/${diffDia >= 0 ? "+$diffDia" : "$diffDia"}';
        }
        final avgSys = bpReadings.map((e) => e.systolic!).reduce((a, b) => a + b) / bpReadings.length;
        final avgDia = bpReadings.map((e) => e.diastolic ?? 80).reduce((a, b) => a + b) / bpReadings.length;
        avgStr = '${avgSys.round()}/${avgDia.round()}';
      }
    } else if (_selectedMetric == 'Heart Rate') {
      unit = 'BPM';
      minY = 50;
      maxY = 120;

      final hrReadings = allReadings.where((r) => r.heartRate != null).toList().reversed.toList();
      for (int i = 0; i < hrReadings.length; i++) {
        primarySpots.add(FlSpot(i.toDouble(), hrReadings[i].heartRate!));
        dateLabels.add(DateFormatter.formatShortDate(hrReadings[i].timestamp));
      }
      if (hrReadings.isNotEmpty) {
        final latest = hrReadings.last.heartRate!;
        latestStr = '${latest.round()}';
        if (hrReadings.length > 1) {
          final prev = hrReadings[hrReadings.length - 2].heartRate!;
          prevStr = '${prev.round()}';
          final diff = (latest - prev).round();
          changeStr = diff >= 0 ? '+$diff' : '$diff';
        }
        final avg = hrReadings.map((e) => e.heartRate!).reduce((a, b) => a + b) / hrReadings.length;
        avgStr = '${avg.round()}';
      }
    } else if (_selectedMetric == 'SpO2') {
      unit = '%';
      minY = 85;
      maxY = 100;

      final spo2Readings = allReadings.where((r) => r.oxygenSaturation != null).toList().reversed.toList();
      for (int i = 0; i < spo2Readings.length; i++) {
        primarySpots.add(FlSpot(i.toDouble(), spo2Readings[i].oxygenSaturation!));
        dateLabels.add(DateFormatter.formatShortDate(spo2Readings[i].timestamp));
      }
      if (spo2Readings.isNotEmpty) {
        final latest = spo2Readings.last.oxygenSaturation!;
        latestStr = '${latest.round()}%';
        if (spo2Readings.length > 1) {
          final prev = spo2Readings[spo2Readings.length - 2].oxygenSaturation!;
          prevStr = '${prev.round()}%';
          final diff = (latest - prev).round();
          changeStr = diff >= 0 ? '+$diff%' : '$diff%';
        }
        final avg = spo2Readings.map((e) => e.oxygenSaturation!).reduce((a, b) => a + b) / spo2Readings.length;
        avgStr = '${avg.round()}%';
      }
    } else if (_selectedMetric == 'Blood Glucose') {
      unit = 'mg/dL';
      minY = 60;
      maxY = 220;

      final glucoseReadings = allReadings.where((r) => r.bloodGlucose != null).toList().reversed.toList();
      for (int i = 0; i < glucoseReadings.length; i++) {
        primarySpots.add(FlSpot(i.toDouble(), glucoseReadings[i].bloodGlucose!));
        dateLabels.add(DateFormatter.formatShortDate(glucoseReadings[i].timestamp));
      }
      if (glucoseReadings.isNotEmpty) {
        final latest = glucoseReadings.last.bloodGlucose!;
        latestStr = '${latest.round()}';
        if (glucoseReadings.length > 1) {
          final prev = glucoseReadings[glucoseReadings.length - 2].bloodGlucose!;
          prevStr = '${prev.round()}';
          final diff = (latest - prev).round();
          changeStr = diff >= 0 ? '+$diff' : '$diff';
        }
        final avg = glucoseReadings.map((e) => e.bloodGlucose!).reduce((a, b) => a + b) / glucoseReadings.length;
        avgStr = '${avg.round()}';
      }
    } else if (_selectedMetric == 'Weight') {
      unit = 'kg';
      minY = 55;
      maxY = 95;

      final weightReadings = allReadings.where((r) => r.weight != null).toList().reversed.toList();
      for (int i = 0; i < weightReadings.length; i++) {
        primarySpots.add(FlSpot(i.toDouble(), weightReadings[i].weight!));
        dateLabels.add(DateFormatter.formatShortDate(weightReadings[i].timestamp));
      }
      if (weightReadings.isNotEmpty) {
        final latest = weightReadings.last.weight!;
        latestStr = latest.toStringAsFixed(1);
        if (weightReadings.length > 1) {
          final prev = weightReadings[weightReadings.length - 2].weight!;
          prevStr = prev.toStringAsFixed(1);
          final diff = latest - prev;
          changeStr = diff >= 0 ? '+${diff.toStringAsFixed(1)}' : diff.toStringAsFixed(1);
        }
        final avg = weightReadings.map((e) => e.weight!).reduce((a, b) => a + b) / weightReadings.length;
        avgStr = avg.toStringAsFixed(1);
      }
    } else {
      // Temperature
      unit = '°C';
      minY = 35.0;
      maxY = 39.5;

      final tempReadings = allReadings.where((r) => r.temperature != null).toList().reversed.toList();
      for (int i = 0; i < tempReadings.length; i++) {
        primarySpots.add(FlSpot(i.toDouble(), tempReadings[i].temperature!));
        dateLabels.add(DateFormatter.formatShortDate(tempReadings[i].timestamp));
      }
      if (tempReadings.isNotEmpty) {
        final latest = tempReadings.last.temperature!;
        latestStr = '${latest.toStringAsFixed(1)}°C';
        if (tempReadings.length > 1) {
          final prev = tempReadings[tempReadings.length - 2].temperature!;
          prevStr = '${prev.toStringAsFixed(1)}°C';
          final diff = latest - prev;
          changeStr = diff >= 0 ? '+${diff.toStringAsFixed(1)}°C' : '${diff.toStringAsFixed(1)}°C';
        }
        final avg = tempReadings.map((e) => e.temperature!).reduce((a, b) => a + b) / tempReadings.length;
        avgStr = '${avg.toStringAsFixed(1)}°C';
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Health Trends'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Metric Selector Pill Carousel
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _metrics.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final m = _metrics[index];
                    final isSelected = _selectedMetric == m;
                    return ChoiceChip(
                      label: Text(m),
                      selected: isSelected,
                      selectedColor: AppColors.primaryLight,
                      backgroundColor: AppColors.surface,
                      labelStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      ),
                      onSelected: (_) => setState(() => _selectedMetric = m),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Timeframe Toggle (7 Days vs 30 Days)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _selectedMetric,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _buildTimeTab(7, '7D'),
                        _buildTimeTab(14, '14D'),
                        _buildTimeTab(30, '30D'),
                        _buildTimeTab(90, '90D'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4 Stat Summary Cards (Latest, Average, Previous, Change)
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryBox('Latest', latestStr, unit, AppColors.primary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryBox('Average', avgStr, unit, AppColors.secondary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryBox('Previous', prevStr, unit, AppColors.textSecondary),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildSummaryBox('Change', changeStr, '', AppColors.statusAttention),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Interactive Line Chart
              TrendLineChart(
                primarySpots: primarySpots,
                secondarySpots: secondarySpots.isNotEmpty ? secondarySpots : null,
                dateLabels: dateLabels,
                primaryLabel: _selectedMetric == 'Blood Pressure' ? 'Systolic' : _selectedMetric,
                secondaryLabel: _selectedMetric == 'Blood Pressure' ? 'Diastolic' : null,
                unit: unit,
                minY: minY,
                maxY: maxY,
                primaryColor: AppColors.primary,
                secondaryColor: AppColors.secondary,
              ),
              const SizedBox(height: 16),

              // Change Notice Indicator
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        size: 22,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.changeDetected,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Net delta for $_selectedMetric is $changeStr $unit across the observed period.',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Safety Disclaimer
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Text(
                  'Automated trend tracking reflects recorded data shifts and is intended for clinical monitoring support only, not medical diagnosis.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF475569),
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeTab(int days, String label) {
    final isSelected = _selectedDays == days;
    return GestureDetector(
      onTap: () => setState(() => _selectedDays = days),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryBox(String label, String value, String unit, Color accentColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
