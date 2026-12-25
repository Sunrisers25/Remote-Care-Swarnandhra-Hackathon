import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../main.dart';
import '../models/health_reading_model.dart';
import '../models/monitoring_plan_model.dart';
import '../models/patient_model.dart';

class PdfReportService {
  PdfReportService._();

  static Future<Uint8List> generateClinicalReportBytes({
    required PatientModel patient,
    required int avgSys,
    required int avgDia,
    required int maxSys,
    required int minSys,
    required int avgHr,
    required List<HealthReadingModel> readings,
    MonitoringPlanModel? plan,
  }) async {
    final pdf = pw.Document();
    final now = DateTime.now();
    final dateFormat = DateFormat('MMMM d, yyyy • HH:mm');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'REMOTECARE RPM CLINICAL REPORT',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'Chronic Disease Remote Patient Monitoring & Telemetry',
                      style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      'Generated: ${dateFormat.format(now)}',
                      style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue50,
                    borderRadius: pw.BorderRadius.circular(6),
                    border: pw.Border.all(color: PdfColors.blue300),
                  ),
                  child: pw.Text(
                    'MRN: ${patient.id.toUpperCase()}',
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue900,
                    ),
                  ),
                ),
              ],
            ),
            pw.Divider(thickness: 1, color: PdfColors.grey400),
            pw.SizedBox(height: 10),

            // Patient Demographic Box
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        patient.name,
                        style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
                      ),
                      pw.Text('Age: ${patient.age}  |  Gender: ${patient.gender}'),
                      pw.Text('Primary Condition: ${patient.primaryCondition}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Program: ${patient.monitoringProgram}'),
                      pw.Text('Attending: ${patient.assignedClinician}'),
                      pw.Text('Phone: ${patient.phone}'),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // Telemetry Highlights Section
            pw.Text(
              'TELEMETRY SUMMARY & VITALS METRICS',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
            ),
            pw.SizedBox(height: 8),

            pw.Row(
              children: [
                _buildSummaryBox('AVERAGE BP', '$avgSys/$avgDia mmHg', PdfColors.blue700),
                pw.SizedBox(width: 8),
                _buildSummaryBox('BP RANGE', '$minSys - $maxSys mmHg', PdfColors.indigo700),
                pw.SizedBox(width: 8),
                _buildSummaryBox('AVERAGE PULSE', '$avgHr BPM', PdfColors.red700),
                pw.SizedBox(width: 8),
                _buildSummaryBox('TRANSMISSIONS', '${readings.length} Logged', PdfColors.green700),
              ],
            ),
            pw.SizedBox(height: 16),

            // Active Care Plan Parameters
            if (plan != null) ...[
              pw.Text(
                'ACTIVE CARE PLAN PARAMETERS',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
              ),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Program Protocol: ${plan.programName} (${plan.frequency})'),
                    pw.Text('Description: ${plan.description}'),
                    pw.SizedBox(height: 4),
                    pw.Text('Alert Rules: Systolic Ceiling 140 mmHg, Diastolic Ceiling 90 mmHg, Max Delta Spike >= 18 mmHg',
                        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800)),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
            ],

            // Readings Log Table
            pw.Text(
              'RECENT TELEMETRY READINGS LOG',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900),
            ),
            pw.SizedBox(height: 6),

            if (readings.isEmpty)
              pw.Text('No historical transmissions available.')
            else
              pw.TableHelper.fromTextArray(
                headers: ['Timestamp', 'Type', 'Value', 'Pulse', 'Status'],
                data: readings.take(8).map((r) {
                  final timeStr = DateFormat('MM/dd HH:mm').format(r.timestamp);
                  String valStr;
                  if (r.systolic != null && r.diastolic != null) {
                    valStr = '${r.systolic!.round()}/${r.diastolic!.round()} mmHg';
                  } else if (r.bloodGlucose != null) {
                    valStr = '${r.bloodGlucose!.round()} mg/dL';
                  } else if (r.oxygenSaturation != null) {
                    valStr = '${r.oxygenSaturation!.round()}% SpO2';
                  } else if (r.temperature != null) {
                    valStr = '${r.temperature!.toStringAsFixed(1)} °C';
                  } else {
                    valStr = '--';
                  }
                  final pulseStr = r.heartRate != null ? '${r.heartRate!.round()} BPM' : '--';
                  final statusStr = r.status.name.toUpperCase();
                  final typeStr = r.systolic != null ? 'BP' : (r.bloodGlucose != null ? 'GLUCOSE' : 'VITALS');
                  return [timeStr, typeStr, valStr, pulseStr, statusStr];
                }).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white, fontSize: 10),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue900),
                rowDecoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
                ),
                cellStyle: const pw.TextStyle(fontSize: 9),
                cellPadding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
              ),

            pw.SizedBox(height: 24),

            // Regulatory Disclaimer & Footer
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Text(
                'Confidential Medical Document - For Authorized Care Team Use Only.\n'
                'Complies with Medicare CPT 99453 / 99454 Remote Physiologic Monitoring documentation criteria.\n'
                'RemoteCare is an automated telemetry platform and does not replace emergency clinical assessment.',
                style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
                textAlign: pw.TextAlign.center,
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildSummaryBox(String title, String value, PdfColor color) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: color, width: 1),
          borderRadius: pw.BorderRadius.circular(6),
          color: PdfColors.white,
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title,
              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: color),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              value,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.black),
            ),
          ],
        ),
      ),
    );
  }

  /// Launch native viewer / print preview dialog or download
  static Future<void> printOrPreviewReport({
    required BuildContext context,
    required PatientModel patient,
    required int avgSys,
    required int avgDia,
    required int maxSys,
    required int minSys,
    required int avgHr,
    required List<HealthReadingModel> readings,
    MonitoringPlanModel? plan,
  }) async {
    // Suppress HIPAA auto-logout while native Android Print/Save dialog is presented
    RemoteCareApp.suppressNextAutoLogout = true;

    final pdfBytes = await generateClinicalReportBytes(
      patient: patient,
      avgSys: avgSys,
      avgDia: avgDia,
      maxSys: maxSys,
      minSys: minSys,
      avgHr: avgHr,
      readings: readings,
      plan: plan,
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdfBytes,
      name: 'RemoteCare_Report_${patient.name.replaceAll(' ', '_')}.pdf',
    );
  }
}
