import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' as sfpdf;

/// Returned payload when a user selects or loads a PDF file.
class PickedPdfDocument {
  const PickedPdfDocument({required this.fileName, required this.bytes});

  final String fileName;
  final Uint8List bytes;
}

/// Abstraction for picking PDF files, generating demo PDFs, and extracting text.
abstract interface class PdfDocumentService {
  Future<PickedPdfDocument?> pickPdf();
  String extractText(Uint8List bytes);
  Uint8List buildSampleStudyPdf();
}

/// Default implementation backed by `file_picker` and `syncfusion_flutter_pdf`.
class DefaultPdfDocumentService implements PdfDocumentService {
  @override
  Future<PickedPdfDocument?> pickPdf() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['pdf'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) {
      return null;
    }
    final PlatformFile file = result.files.first;
    final Uint8List? bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      return null;
    }
    return PickedPdfDocument(fileName: file.name, bytes: bytes);
  }

  @override
  String extractText(Uint8List bytes) {
    final sfpdf.PdfDocument document = sfpdf.PdfDocument(inputBytes: bytes);
    try {
      final String rawText = sfpdf.PdfTextExtractor(document).extractText();
      return rawText.replaceAll(RegExp(r'\s+'), ' ').trim();
    } finally {
      document.dispose();
    }
  }

  @override
  Uint8List buildSampleStudyPdf() {
    final sfpdf.PdfDocument document = sfpdf.PdfDocument();
    final sfpdf.PdfFont titleFont = sfpdf.PdfStandardFont(
      sfpdf.PdfFontFamily.helvetica,
      20,
      style: sfpdf.PdfFontStyle.bold,
    );
    final sfpdf.PdfFont bodyFont = sfpdf.PdfStandardFont(
      sfpdf.PdfFontFamily.helvetica,
      12,
    );

    const List<Map<String, String>> pages = <Map<String, String>>[
      <String, String>{
        'title': 'Page 1: Software Engineering Architecture Overview',
        'body':
            'Software engineering applies systematic, disciplined, and quantifiable '
            'approaches to software development, operation, and maintenance. '
            'Layered architecture separates Presentation, Application, Domain, and '
            'Data responsibilities so business rules remain testable and independent.\n\n'
            'Key Principles:\n'
            '- Single Responsibility Principle (SRP)\n'
            '- Dependency Inversion Principle (DIP)\n'
            '- Separation of Concerns and Testability\n'
            '- Traceability from Requirements (SRS) to Automated Tests',
      },
      <String, String>{
        'title': 'Page 2: Design Patterns & Requirements Engineering',
        'body':
            'Functional requirements define what the system must do, whereas '
            'non-functional requirements constrain reliability, portability, '
            'maintainability, and usability.\n\n'
            'Applied Patterns in Study PDF Reader:\n'
            '1. Observer Pattern: ChangeNotifier synchronizes UI state reactively.\n'
            '2. Repository Pattern: Abstracts SharedPreferences from domain rules.\n'
            '3. Adapter / Facade Pattern: Guards hardware sensors and WebView calls.\n'
            '4. Strategy Pattern: Generates TXT, RFC-4180 CSV, and Markdown reports.',
      },
      <String, String>{
        'title': 'Page 3: Cloud Security, DevSecOps & Audit Readiness',
        'body':
            'Modern systems combine engineering velocity with governance, risk, and '
            'compliance controls. Highlight any term on this page to test Google '
            'Translate, search, vocabulary saving, notes, AI prompts, or speed reading!\n\n'
            'Try selecting words like "Resilience", "Observability", or "Compliance" '
            'to inspect the interactive study workflow and export your study notes.',
      },
    ];

    for (final Map<String, String> pageContent in pages) {
      final sfpdf.PdfPage page = document.pages.add();
      final double width = page.getClientSize().width;
      page.graphics.drawString(
        pageContent['title']!,
        titleFont,
        bounds: Rect.fromLTWH(0, 0, width, 45),
      );
      page.graphics.drawString(
        pageContent['body']!,
        bodyFont,
        bounds: Rect.fromLTWH(0, 55, width, 600),
      );
    }

    try {
      return Uint8List.fromList(document.saveSync());
    } finally {
      document.dispose();
    }
  }
}
