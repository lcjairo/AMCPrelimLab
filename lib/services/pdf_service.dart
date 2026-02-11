import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {
  static Future<void> exportNotesToPdf(List<Map<String, dynamic>> notes) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Text('Saved Notes', style: pw.TextStyle(fontSize: 20)),
          pw.SizedBox(height: 12),
          ...notes.map((n) {
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('Subject: ${n['personaName'] ?? ''}'),
                  pw.Text('Role: ${n['role'] ?? ''}', style: pw.TextStyle(color: PdfColors.grey700)),
                  pw.SizedBox(height: 6),
                  pw.Text((n['text'] ?? '').toString()),
                ],
              ),
            );
          }),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }
}
