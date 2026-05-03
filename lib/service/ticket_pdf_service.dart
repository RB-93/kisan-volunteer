import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Dynamically pick font size based on name length.
/// (Simple & stable — works with pdf: ^3.11.0)
double _fontSizeForName(String name) {
  final len = name.length;

  if (len <= 18) return 18; // short names
  if (len <= 24) return 16;
  if (len <= 32) return 14;
  return 12; // very long names
}

/// Build the EXACT 80mm × 38mm printable info area
/// placed inside the full badge size.
Future<Uint8List> buildBadgeInfoAreaPdf({
  required String fullName,
  String? designation,
  String? companyName,
  required Uint8List profileImageBytes,
}) async {
  final doc = pw.Document();

  // ===== Full Physical Badge =====
  const badgeWidthMm = 87.64;
  const badgeHeightMm = 125.0;

  // ===== Red Rectangle (Print Area) =====
  const infoWidthMm = 80.0;
  const infoHeightMm = 38.0;

  // ===== Placement =====
  const infoLeftMm = 3.82;
  const infoTopMm = 35.0; // moved UP by 1 cm (10mm)

  final pageFormat = PdfPageFormat(
    badgeWidthMm * PdfPageFormat.mm,
    badgeHeightMm * PdfPageFormat.mm,
  );

  // Dynamic name font size
  final nameFontSize = _fontSizeForName(fullName);

  doc.addPage(
    pw.Page(
      margin: pw.EdgeInsets.zero,
      pageFormat: pageFormat,
      build: (ctx) {
        return pw.Container(
          width: pageFormat.width,
          height: pageFormat.height,
          color: PdfColors.white,
          child: pw.Padding(
            padding: pw.EdgeInsets.only(
              left: infoLeftMm * PdfPageFormat.mm,
              top: infoTopMm * PdfPageFormat.mm,
              right:
                  (badgeWidthMm - infoLeftMm - infoWidthMm) * PdfPageFormat.mm,
              bottom:
                  (badgeHeightMm - infoTopMm - infoHeightMm) * PdfPageFormat.mm,
            ),
            child: pw.Container(
              width: infoWidthMm * PdfPageFormat.mm,
              height: infoHeightMm * PdfPageFormat.mm,

              // Uncomment for debugging area outline:
              // decoration: pw.BoxDecoration(
              //   border: pw.Border.all(color: PdfColors.red),
              // ),

              padding: pw.EdgeInsets.only(
                left: 6 * PdfPageFormat.mm, // increased by +5mm
                right: 6 * PdfPageFormat.mm, // increased by +5mm
                top: 3 * PdfPageFormat.mm,
              ),

              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // ================= LEFT TEXT BLOCK =================
                  pw.Expanded(
                    flex: 3,
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        // FULL NAME with auto size
                        pw.Text(
                          fullName,
                          style: pw.TextStyle(
                            fontSize: nameFontSize,
                            fontWeight: pw.FontWeight.bold,
                          ),
                          maxLines: 2,
                          softWrap: true,
                        ),
                        pw.SizedBox(height: 3 * PdfPageFormat.mm),

                        // DESIGNATION
                        pw.Text(
                         designation ?? '',
                          style: pw.TextStyle(
                            fontSize: 9,
                            color: PdfColors.grey700,
                          ),
                          maxLines: 1,
                          softWrap: false,
                        ),
                        pw.SizedBox(height: 3 * PdfPageFormat.mm),

                        // COMPANY NAME
                        pw.Text(
                         companyName ?? '',
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                          ),
                          maxLines: 3,
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),

                  pw.SizedBox(width: 4 * PdfPageFormat.mm),

                  // ================= RIGHT PROFILE IMAGE =================
                  pw.ClipRRect(
                    horizontalRadius: 3 * PdfPageFormat.mm,
                    verticalRadius: 3 * PdfPageFormat.mm,
                    child: pw.Container(
                      width: 20 * PdfPageFormat.mm,
                      height: 25 * PdfPageFormat.mm,
                      child: pw.Image(
                        pw.MemoryImage(profileImageBytes),
                        fit: pw.BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  return doc.save();
}
