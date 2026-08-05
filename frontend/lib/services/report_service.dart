import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class ReportService {
  static Future<void> generateAndDownloadReport({
    required String elderName,
    required String guardianName,
    required int totalScanned,
    required int blocked,
    required int safe,
    required Map<String, Map<String, int>> dailyStats,
  }) async {
    final pdf = pw.Document();

    // Cyber Theme Colors
    final primaryColor = PdfColor.fromHex('#00D4FF'); // Cyan
    final dangerColor = PdfColor.fromHex('#FF3D71'); // Red
    final successColor = PdfColor.fromHex('#00E096'); // Green
    final bgColor = PdfColor.fromHex('#0A0E14'); // Dark BG
    final cardColor = PdfColor.fromHex('#151A22'); // Card BG

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Container(
            color: bgColor,
            child: pw.Padding(
              padding: const pw.EdgeInsets.all(30),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Header
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('ELDERSHIELD SECURITY SYSTEM',
                              style: pw.TextStyle(
                                  color: primaryColor,
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold)),
                          pw.SizedBox(height: 4),
                          pw.Text('WEEKLY THREAT AUDIT',
                              style: pw.TextStyle(
                                  color: PdfColors.white,
                                  fontSize: 24,
                                  fontWeight: pw.FontWeight.bold)),
                        ],
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text('REPORT ID: ${DateTime.now().millisecondsSinceEpoch}',
                              style: pw.TextStyle(color: PdfColors.grey400, fontSize: 8)),
                          pw.Text(DateFormat('dd MMM yyyy').format(DateTime.now()),
                              style: pw.TextStyle(color: primaryColor, fontSize: 10)),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 30),
                  pw.Divider(color: PdfColor.fromHex('#1E2733')),
                  pw.SizedBox(height: 20),

                  // Entity Info
                  pw.Row(children: [
                    _infoBox('PROTECTED ELDER', elderName, primaryColor),
                    pw.SizedBox(width: 20),
                    _infoBox('GUARDIAN', guardianName, PdfColors.purple),
                  ]),
                  pw.SizedBox(height: 30),

                  // Stats Cards
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      _statCard('TOTAL SCANS', totalScanned.toString(), primaryColor, cardColor),
                      _statCard('THREATS BLOCKED', blocked.toString(), dangerColor, cardColor),
                      _statCard('SAFE MESSAGES', safe.toString(), successColor, cardColor),
                    ],
                  ),
                  pw.SizedBox(height: 40),

                  // Weekly Breakdown Header
                  pw.Text('WEEKLY THREAT DISTRIBUTION',
                      style: pw.TextStyle(
                          color: primaryColor,
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 15),

                  // Table for daily stats
                  pw.Table(
                    border: pw.TableBorder.all(color: PdfColor.fromHex('#1E2733')),
                    children: [
                      pw.TableRow(
                        decoration: pw.BoxDecoration(color: cardColor),
                        children: [
                          _tableCell('DAY', isHeader: true),
                          _tableCell('HIGH RISK', isHeader: true),
                          _tableCell('SUSPICIOUS', isHeader: true),
                          _tableCell('SAFE', isHeader: true),
                        ],
                      ),
                      ...dailyStats.entries.map((entry) {
                        return pw.TableRow(
                          children: [
                            _tableCell(entry.key),
                            _tableCell(entry.value['high'].toString()),
                            _tableCell(entry.value['suspicious'].toString()),
                            _tableCell(entry.value['safe'].toString()),
                          ],
                        );
                      }).toList(),
                    ],
                  ),

                  pw.Spacer(),

                  // Footer
                  pw.Divider(color: PdfColor.fromHex('#1E2733')),
                  pw.SizedBox(height: 10),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('© 2026 ELDERSHIELD QUANTUM SECURITY',
                          style: pw.TextStyle(color: PdfColors.grey600, fontSize: 8)),
                      pw.Text('ENCRYPTED DOCUMENT // LEVEL 4 CLEARANCE',
                          style: pw.TextStyle(color: dangerColor, fontSize: 8)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _infoBox(String label, String value, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 0.5),
        color: PdfColor.fromHex('#0D1117'),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(color: color, fontSize: 7)),
          pw.Text(value.toUpperCase(), style: pw.TextStyle(color: PdfColors.white, fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static pw.Widget _statCard(String label, String value, PdfColor color, PdfColor cardColor) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(15),
      decoration: pw.BoxDecoration(
        color: cardColor,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(value, style: pw.TextStyle(color: color, fontSize: 24, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(label, style: pw.TextStyle(color: PdfColors.grey400, fontSize: 8)),
        ],
      ),
    );
  }

  static pw.Widget _tableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(
          color: isHeader ? PdfColor.fromHex('#00D4FF') : PdfColors.white,
          fontSize: 9,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
