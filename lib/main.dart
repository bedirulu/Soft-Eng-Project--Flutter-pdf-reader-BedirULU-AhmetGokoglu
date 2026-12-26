import 'dart:async';

import 'package:flutter/material.dart';

import 'application/reader_controller.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/shared_prefs_storage_repository.dart';
import 'data/services/device_feedback_service.dart';
import 'data/services/external_link_service.dart';
import 'data/services/pdf_picker_service.dart';
import 'domain/repositories/reader_storage_repository.dart';
import 'presentation/screens/reader_home_screen.dart';

const String kUygulamaAdi = 'PDF Okuyucu';

void main() {
  runApp(const DevSecOpsReader());
}

/// Root widget composing application dependencies and applying the active
/// Material 3 theme mode.
class DevSecOpsReader extends StatefulWidget {
  const DevSecOpsReader({
    super.key,
    this.storageRepository,
    this.feedbackService,
    this.pdfService,
    this.externalLinkService,
    this.enableBackgroundTimers = true,
  });

  final ReaderStorageRepository? storageRepository;
  final DeviceFeedbackService? feedbackService;
  final PdfDocumentService? pdfService;
  final ExternalLinkService? externalLinkService;
  final bool enableBackgroundTimers;

  @override
  State<DevSecOpsReader> createState() => _DevSecOpsReaderState();
}

class _DevSecOpsReaderState extends State<DevSecOpsReader> {
  late final ReaderController _controller;
  late final ExternalLinkService _externalLinkService;

  @override
  void initState() {
    super.initState();
    _externalLinkService =
        widget.externalLinkService ?? PlatformExternalLinkService();
    _controller = ReaderController(
      storageRepository:
          widget.storageRepository ?? SharedPrefsStorageRepository(),
      feedbackService:
          widget.feedbackService ?? PlatformDeviceFeedbackService(),
      pdfService: widget.pdfService ?? DefaultPdfDocumentService(),
      enableBackgroundTimers: widget.enableBackgroundTimers,
    );
    unawaited(_controller.initialize());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.settings.isDarkMode
              ? ThemeMode.dark
              : ThemeMode.light,
          home: ReaderHomeScreen(
            controller: _controller,
            externalLinkService: _externalLinkService,
          ),
        );
      },
    );
  }
}

/// Backward-compatible alias preserved for earlier class references.
class PdfReader extends DevSecOpsReader {
  const PdfReader({super.key});
}
