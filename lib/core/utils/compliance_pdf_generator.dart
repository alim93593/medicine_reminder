import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class CompliancePdfLabels {
  final String reportTitle;
  final String summaryTitle;
  final String percentLabel;
  final String takenLabel;
  final String missedLabel;
  final String totalLabel;
  final String dosesTitle;
  final String colTime;
  final String colMedicine;
  final String colDetails;
  final String colStatus;

  const CompliancePdfLabels({
    required this.reportTitle,
    required this.summaryTitle,
    required this.percentLabel,
    required this.takenLabel,
    required this.missedLabel,
    required this.totalLabel,
    required this.dosesTitle,
    required this.colTime,
    required this.colMedicine,
    required this.colDetails,
    required this.colStatus,
  });
}

class CompliancePdfData {
  final DateTime date;
  final int takenCount;
  final int missedCount;
  final int totalCount;
  final double compliancePercent;
  final List<CompliancePdfDose> doses;
  final bool isRtl;
  final CompliancePdfLabels labels;

  const CompliancePdfData({
    required this.date,
    required this.takenCount,
    required this.missedCount,
    required this.totalCount,
    required this.compliancePercent,
    required this.doses,
    required this.isRtl,
    required this.labels,
  });
}

class CompliancePdfDose {
  final String time;
  final String medicineName;
  final String details;
  final String status;
  final String? takenAt;

  const CompliancePdfDose({
    required this.time,
    required this.medicineName,
    required this.details,
    required this.status,
    this.takenAt,
  });
}

class CompliancePdfGenerator {
  static pw.Font? _regularFont;
  static pw.Font? _boldFont;

  static Future<void> _loadFonts() async {
    if (_regularFont != null) return;
    final regularData = await rootBundle.load('assets/fonts/FreeSerif/FreeSerif.ttf');
    final boldData = await rootBundle.load('assets/fonts/FreeSerif/FreeSerifBold.ttf');
    _regularFont = pw.Font.ttf(regularData);
    _boldFont = pw.Font.ttf(boldData);
  }

  static Future<void> generateAndShare({
    required CompliancePdfData data,
  }) async {
    await _loadFonts();

    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: data.isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(
          base: _regularFont!,
          bold: _boldFont!,
        ),
        margin: const pw.EdgeInsets.symmetric(horizontal: 40, vertical: 50),
        build: (context) => _buildPage(data),
      ),
    );

    final bytes = await pdf.save();
    final name = 'compliance_report_${data.date.year}-${data.date.month.toString().padLeft(2, '0')}-${data.date.day.toString().padLeft(2, '0')}';

    await Printing.layoutPdf(
      onLayout: (format) async => bytes,
      name: name,
    );
  }

  static List<pw.Widget> _buildPage(CompliancePdfData data) {
    return [
      _buildHeader(data),
      pw.SizedBox(height: 30),
      _buildSummaryCard(data),
      pw.SizedBox(height: 30),
      _buildDosesTable(data),
    ];
  }

  static pw.Widget _buildHeader(CompliancePdfData data) {
    final dateStr = '${data.date.year}/${data.date.month.toString().padLeft(2, '0')}/${data.date.day.toString().padLeft(2, '0')}';
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        pw.Text(
          data.labels.reportTitle,
          style: pw.TextStyle(
            fontSize: 28,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey100,
            borderRadius: pw.BorderRadius.circular(8),
          ),
          child: pw.Text(
            dateStr,
            style: pw.TextStyle(
              fontSize: 16,
              color: PdfColors.grey700,
            ),
          ),
        ),
        pw.SizedBox(height: 16),
        pw.Divider(height: 2, color: PdfColors.blue200),
      ],
    );
  }

  static pw.Widget _buildSummaryCard(CompliancePdfData data) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.all(24),
      decoration: pw.BoxDecoration(
        color: PdfColors.blue50,
        borderRadius: pw.BorderRadius.circular(16),
        border: pw.Border.all(color: PdfColors.blue200, width: 1.5),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Text(
            data.labels.summaryTitle,
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('${data.compliancePercent.round()}%', data.labels.percentLabel, PdfColors.blue800),
              _buildStatItem('${data.takenCount}', data.labels.takenLabel, PdfColors.green800),
              _buildStatItem('${data.missedCount}', data.labels.missedLabel, PdfColors.red800),
              _buildStatItem('${data.totalCount}', data.labels.totalLabel, PdfColors.grey800),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildStatItem(String value, String label, PdfColor valueColor) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: PdfColors.grey200),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 28,
              fontWeight: pw.FontWeight.bold,
              color: valueColor,
            ),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 14,
              color: PdfColors.grey600,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildDosesTable(CompliancePdfData data) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          data.labels.dosesTitle,
          style: pw.TextStyle(
            fontSize: 20,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue900,
          ),
        ),
        pw.SizedBox(height: 14),
        pw.TableHelper.fromTextArray(
          headerStyle: pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            fontSize: 14,
            color: PdfColors.white,
          ),
          cellStyle: pw.TextStyle(fontSize: 13),
          headerDecoration: const pw.BoxDecoration(
            color: PdfColors.blue800,
          ),
          headerPadding: const pw.EdgeInsets.all(12),
          cellPadding: const pw.EdgeInsets.all(12),
          cellHeight: 44,
          cellAlignments: {
            0: data.isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
            1: data.isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
            2: data.isRtl ? pw.Alignment.centerRight : pw.Alignment.centerLeft,
            3: pw.Alignment.center,
          },
          headers: [
            data.labels.colTime,
            data.labels.colMedicine,
            data.labels.colDetails,
            data.labels.colStatus,
          ],
          data: data.doses.map((dose) => [
            dose.time,
            dose.medicineName,
            dose.details,
            dose.takenAt ?? dose.status,
          ]).toList(),
          oddRowDecoration: const pw.BoxDecoration(
            color: PdfColors.grey50,
          ),
          border: pw.TableBorder(
            horizontalInside: pw.BorderSide(color: PdfColors.grey200, width: 0.5),
          ),
        ),
      ],
    );
  }
}