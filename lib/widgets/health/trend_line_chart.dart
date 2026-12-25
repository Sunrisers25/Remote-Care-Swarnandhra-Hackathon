import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class TrendLineChart extends StatefulWidget {
  final List<FlSpot> primarySpots;
  final List<FlSpot>? secondarySpots; // e.g. Diastolic for BP
  final List<String>? dateLabels; // e.g. "Sep 11", "Sep 10"
  final String primaryLabel;
  final String? secondaryLabel;
  final String unit;
  final Color primaryColor;
  final Color secondaryColor;
  final double minY;
  final double maxY;

  const TrendLineChart({
    super.key,
    required this.primarySpots,
    this.secondarySpots,
    this.dateLabels,
    this.primaryLabel = 'Value',
    this.secondaryLabel,
    required this.unit,
    this.primaryColor = AppColors.primary,
    this.secondaryColor = AppColors.secondary,
    required this.minY,
    required this.maxY,
  });

  @override
  State<TrendLineChart> createState() => _TrendLineChartState();
}

class _TrendLineChartState extends State<TrendLineChart> {
  int? _touchedIndex;
  double? _touchedPrimaryVal;
  double? _touchedSecondaryVal;

  @override
  void initState() {
    super.initState();
    _selectLatestReading();
  }

  @override
  void didUpdateWidget(TrendLineChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.primarySpots != widget.primarySpots) {
      _selectLatestReading();
    }
  }

  void _selectLatestReading() {
    if (widget.primarySpots.isNotEmpty) {
      final lastIdx = widget.primarySpots.length - 1;
      _touchedIndex = lastIdx;
      _touchedPrimaryVal = widget.primarySpots[lastIdx].y;
      if (widget.secondarySpots != null &&
          widget.secondarySpots!.length > lastIdx) {
        _touchedSecondaryVal = widget.secondarySpots![lastIdx].y;
      } else {
        _touchedSecondaryVal = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.primarySpots.isEmpty) {
      return Container(
        height: 220,
        alignment: Alignment.center,
        child: const Text(
          'No trend data available for this range',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    final hasSecondary =
        widget.secondarySpots != null && widget.secondarySpots!.isNotEmpty;

    return RepaintBoundary(
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(10, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Floating Interactive Reading Banner
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFCBD5E1),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: const BoxDecoration(
                      color: Color(0xFF0F172A),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.insights_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              _touchedIndex != null &&
                                      widget.dateLabels != null &&
                                      _touchedIndex! < widget.dateLabels!.length
                                  ? widget.dateLabels![_touchedIndex!]
                                  : 'Reading #${(_touchedIndex ?? 0) + 1}',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF475569),
                                letterSpacing: 0.3,
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              'Tap dot to view',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            RichText(
                              text: TextSpan(
                                text: '${widget.primaryLabel}: ',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        '${_touchedPrimaryVal?.round() ?? "--"} ${widget.unit}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: widget.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasSecondary && _touchedSecondaryVal != null)
                              RichText(
                                text: TextSpan(
                                  text: '${widget.secondaryLabel ?? "Diastolic"}: ',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                  children: [
                                    TextSpan(
                                      text:
                                          '${_touchedSecondaryVal!.round()} ${widget.unit}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: widget.secondaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (widget.primarySpots.length - 1)
                      .toDouble()
                      .clamp(1.0, 30.0),
                  minY: widget.minY,
                  maxY: widget.maxY,
                    lineTouchData: LineTouchData(
                      enabled: true,
                      handleBuiltInTouches: true,
                      touchSpotThreshold: 24, // Wider touch & hover target area
                      getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                        return spotIndexes.map((index) {
                          return TouchedSpotIndicatorData(
                            FlLine(
                              color: AppColors.primary.withOpacity(0.5),
                              strokeWidth: 2,
                              dashArray: [4, 4],
                            ),
                            FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, idx) {
                                return FlDotCirclePainter(
                                  radius: 7,
                                  color: Colors.white,
                                  strokeWidth: 3.5,
                                  strokeColor: barData.color ?? AppColors.primary,
                                );
                              },
                            ),
                          );
                        }).toList();
                      },
                      touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                        if (touchResponse == null ||
                            touchResponse.lineBarSpots == null ||
                            touchResponse.lineBarSpots!.isEmpty) {
                          return;
                        }
                        final spot = touchResponse.lineBarSpots!.first;
                        final idx = spot.spotIndex;
                        setState(() {
                          _touchedIndex = idx;
                          if (idx >= 0 && idx < widget.primarySpots.length) {
                            _touchedPrimaryVal = widget.primarySpots[idx].y;
                          }
                          if (hasSecondary &&
                              idx >= 0 &&
                              idx < widget.secondarySpots!.length) {
                            _touchedSecondaryVal = widget.secondarySpots![idx].y;
                          } else {
                            _touchedSecondaryVal = null;
                          }
                        });
                      },
                      touchTooltipData: LineTouchTooltipData(
                        tooltipBorder: const BorderSide(
                          color: Color(0xFF475569),
                          width: 1.5,
                        ),
                        tooltipPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        getTooltipColor: (_) => const Color(0xFF0F172A), // Deep high-contrast midnight slate
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((spot) {
                            final isPrimary = spot.barIndex == 0;
                            final label = isPrimary
                                ? widget.primaryLabel
                                : (widget.secondaryLabel ?? 'Diastolic');
                            final spotColor = isPrimary
                                ? const Color(0xFF38BDF8) // High contrast Sky Blue
                                : const Color(0xFF34D399); // High contrast Emerald
                            final idx = spot.spotIndex;
                            final dateStr = (widget.dateLabels != null &&
                                    idx < widget.dateLabels!.length)
                                ? widget.dateLabels![idx]
                                : 'Reading #${idx + 1}';
                            return LineTooltipItem(
                              '$label: ${spot.y.round()} ${widget.unit}\n',
                              TextStyle(
                                color: spotColor,
                                fontWeight: FontWeight.w800,
                                fontSize: 14,
                                height: 1.35,
                              ),
                              children: [
                                TextSpan(
                                  text: dateStr,
                                  style: const TextStyle(
                                    color: Color(0xFFCBD5E1),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            );
                          }).toList();
                        },
                      ),
                    ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: (widget.maxY - widget.minY) > 20
                        ? (widget.maxY - widget.minY) / 4
                        : 5,
                    getDrawingHorizontalLine: (value) => const FlLine(
                      color: AppColors.surfaceVariant,
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (value, meta) {
                          if (value == widget.minY || value == widget.maxY) {
                            return const SizedBox();
                          }
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textMuted,
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: (widget.primarySpots.length / 4)
                            .ceilToDouble()
                            .clamp(1.0, 10.0),
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < widget.primarySpots.length) {
                            final isSelected = _touchedIndex == index;
                            return Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                'D${index + 1}',
                                style: TextStyle(
                                  fontSize: isSelected ? 11 : 10,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? widget.primaryColor
                                      : AppColors.textMuted,
                                ),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    // Primary Line
                    LineChartBarData(
                      spots: widget.primarySpots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      color: widget.primaryColor,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          final isSelected = _touchedIndex == index;
                          return FlDotCirclePainter(
                            radius: isSelected ? 6 : 4,
                            color: isSelected
                                ? widget.primaryColor
                                : Colors.white,
                            strokeWidth: isSelected ? 3 : 2.5,
                            strokeColor: isSelected
                                ? Colors.white
                                : widget.primaryColor,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: !hasSecondary,
                        gradient: LinearGradient(
                          colors: [
                            widget.primaryColor.withOpacity(0.2),
                            widget.primaryColor.withOpacity(0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                    // Secondary Line
                    if (hasSecondary)
                      LineChartBarData(
                        spots: widget.secondarySpots!,
                        isCurved: true,
                        curveSmoothness: 0.35,
                        color: widget.secondaryColor,
                        barWidth: 3,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            final isSelected = _touchedIndex == index;
                            return FlDotCirclePainter(
                              radius: isSelected ? 6 : 4,
                              color: isSelected
                                  ? widget.secondaryColor
                                  : Colors.white,
                              strokeWidth: isSelected ? 3 : 2.5,
                              strokeColor: isSelected
                                  ? Colors.white
                                  : widget.secondaryColor,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
