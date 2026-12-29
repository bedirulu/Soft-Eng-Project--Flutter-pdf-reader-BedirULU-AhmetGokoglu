import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_projesi/application/reader_controller.dart';
import 'package:pdf_projesi/core/constants/app_constants.dart';
import 'package:pdf_projesi/core/localization/app_localizations.dart';
import 'package:pdf_projesi/data/repositories/in_memory_storage_repository.dart';
import 'package:pdf_projesi/data/repositories/shared_prefs_storage_repository.dart';
import 'package:pdf_projesi/data/services/device_feedback_service.dart';
import 'package:pdf_projesi/data/services/pdf_picker_service.dart';
import 'package:pdf_projesi/domain/models/reader_settings.dart';
import 'package:pdf_projesi/domain/models/recent_file.dart';
import 'package:pdf_projesi/domain/models/study_note.dart';
import 'package:pdf_projesi/domain/models/text_highlight.dart';
import 'package:pdf_projesi/domain/services/prompt_builder.dart';
import 'package:pdf_projesi/domain/services/report_exporter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AiPromptBuilder', () {
    test('builds localized prompts and target URIs', () {
      final String trPrompt = AiPromptBuilder.buildPrompt(
        'SOLID',
        AiActionType.explain,
        languageCode: 'tr',
      );
      final String enPrompt = AiPromptBuilder.buildPrompt(
        'SOLID',
        AiActionType.summarize,
        languageCode: 'en',
      );

      expect(trPrompt, contains('SOLID'));
      expect(trPrompt, contains('açıkla'));
      expect(enPrompt, contains('Summarize'));

      final Uri chatGpt = AiPromptBuilder.buildAiUri(enPrompt, AiProvider.chatGpt);
      final Uri gemini = AiPromptBuilder.buildAiUri(enPrompt, AiProvider.gemini);
      final Uri tdk = AiPromptBuilder.buildTdkUri('mimari');

      expect(chatGpt.host, 'chatgpt.com');
      expect(gemini.host, 'gemini.google.com');
      expect(tdk.host, 'sozluk.gov.tr');
    });

    test('enforces input length bounds, validates schemes, and sanitizes translate lang', () {
      final String huge = 'A' * (AppConstants.maxPromptSourceLength + 400);
      final String truncated = AiPromptBuilder.truncateForQuery(huge);
      expect(truncated.length, AppConstants.maxPromptSourceLength);

      expect(AiPromptBuilder.isAllowedWebUri(Uri.parse('https://chatgpt.com')), isTrue);
      expect(AiPromptBuilder.isAllowedWebUri(Uri.parse('http://example.com')), isTrue);
      expect(AiPromptBuilder.isAllowedWebUri(Uri.parse('javascript:alert(1)')), isFalse);
      expect(AiPromptBuilder.isAllowedWebUri(Uri.parse('file:///etc/passwd')), isFalse);
      expect(AiPromptBuilder.isAllowedWebUri(Uri.parse('data:text/html,<script>')), isFalse);

      final Uri badLang = AiPromptBuilder.buildTranslateUri(
        'test',
        sourceLang: 'bad&inject=1',
        targetLang: '../x',
      );
      expect(badLang.queryParameters['sl'], 'auto');
      expect(badLang.queryParameters['tl'], 'tr');
      expect(AiPromptBuilder.buildSearchUri('OOP', languageCode: 'en').queryParameters['q'], 'OOP meaning');
      expect(AiPromptBuilder.buildSearchUri('OOP', languageCode: 'es').queryParameters['q'], 'OOP qué es');
    });
  });

  group('ReportExporter', () {
    test('exports TXT, RFC-4180 CSV, and Markdown with notes and highlights', () {
      final DateTime timestamp = DateTime.utc(2026, 12, 22);
      final List<StudyNote> notes = <StudyNote>[
        StudyNote(
          id: '1',
          selectedText: 'Design, "Pattern"',
          noteText: 'Includes comma, quote',
          page: 2,
          createdAt: timestamp,
        ),
      ];
      final List<TextHighlight> highlights = <TextHighlight>[
        TextHighlight(
          id: '2',
          selectedText: 'Observer',
          colorName: 'Yellow',
          colorValue: 0xFFFFEB3B,
          page: 2,
          createdAt: timestamp,
        ),
      ];

      final String txt = ReportExporter.export(
        format: ExportFormat.txt,
        fileName: 'se_notes.pdf',
        bookmarks: <int>{3, 1},
        vocabulary: <String>['Resilience'],
        notes: notes,
        highlights: highlights,
        l10n: const AppLocalizations('en'),
        exportedAt: timestamp,
      );
      expect(txt, contains('Page 1'));
      expect(txt, contains('Page 3'));
      expect(txt, contains('Resilience'));
      expect(txt, contains('Observer'));

      final String csv = ReportExporter.export(
        format: ExportFormat.csv,
        fileName: 'se_notes.pdf',
        bookmarks: <int>{1},
        vocabulary: <String>['Resilience'],
        notes: notes,
        highlights: highlights,
        l10n: const AppLocalizations('en'),
        exportedAt: timestamp,
      );
      expect(csv, contains('type,page,text,detail'));
      expect(csv, contains('"Design, ""Pattern"""'));
      expect(csv, contains('"Includes comma, quote"'));
      expect(csv, contains('highlight,2,Observer,Yellow'));

      final String md = ReportExporter.export(
        format: ExportFormat.markdown,
        fileName: 'se_notes.pdf',
        bookmarks: <int>{2},
        vocabulary: <String>['Resilience'],
        notes: notes,
        highlights: highlights,
        l10n: const AppLocalizations('en'),
        exportedAt: timestamp,
      );
      expect(md, contains('# PDF Reader — Study Report'));
      expect(md, contains('## Highlights'));
      expect(md, contains('`Resilience`'));
    });

    test('neutralizes formula injection payloads in CSV export', () {
      final String csv = ReportExporter.export(
        format: ExportFormat.csv,
        fileName: 'security.pdf',
        bookmarks: <int>{},
        vocabulary: <String>['=CMD()'],
        notes: <StudyNote>[
          StudyNote(
            id: 'n1',
            selectedText: '+1+1',
            noteText: '@danger',
            page: 1,
            createdAt: DateTime.utc(2026, 12, 26),
          ),
        ],
        highlights: <TextHighlight>[],
        l10n: const AppLocalizations('en'),
        exportedAt: DateTime.utc(2026, 12, 26),
      );
      expect(csv, contains("vocabulary,,'=CMD(),"));
      expect(csv, contains("note,1,'+1+1,'@danger"));
    });
  });

  group('DefaultPdfDocumentService', () {
    test('builds valid sample PDF bytes and extracts text cleanly', () {
      final DefaultPdfDocumentService service = DefaultPdfDocumentService();
      final Uint8List bytes = service.buildSampleStudyPdf();
      expect(bytes, isNotEmpty);

      final String text = service.extractText(bytes);
      expect(text, contains('Software Engineering Architecture Overview'));
      expect(text, contains('Observer Pattern'));
      expect(text, contains('DevSecOps'));
    });
  });

  group('ReaderController', () {
    late InMemoryStorageRepository storage;
    late NoOpDeviceFeedbackService feedback;
    late DefaultPdfDocumentService pdfService;
    late ReaderController controller;

    setUp(() async {
      storage = InMemoryStorageRepository();
      feedback = NoOpDeviceFeedbackService();
      pdfService = DefaultPdfDocumentService();
      controller = ReaderController(
        storageRepository: storage,
        feedbackService: feedback,
        pdfService: pdfService,
        enableBackgroundTimers: false,
      );
      await controller.initialize();
    });

    tearDown(() {
      controller.dispose();
    });

    test('opens sample PDF, toggles reading mode, and saves study artifacts', () async {
      await controller.openSamplePdf();
      expect(controller.hasDocument, isTrue);
      expect(controller.activeFileName, 'Software_Engineering_Study_Sample.pdf');

      final int? restored = controller.handleDocumentLoaded(3);
      expect(restored, isNull);
      expect(controller.stats.totalPages, 3);

      controller.toggleReadingMode();
      expect(controller.isReadingMode, isTrue);
      controller.setReadingMode(false);
      expect(controller.isReadingMode, isFalse);

      await controller.toggleBookmark(2);
      await controller.addNote(
        selectedText: 'Layered Architecture',
        noteText: 'Separates UI from domain rules',
      );
      await controller.addHighlight(
        selectedText: 'Repository Pattern',
        colorName: 'Sarı',
        colorValue: 0xFFFFEB3B,
      );
      await controller.addVocabularyWord('Observability');
      controller.handlePageChanged(oldPage: 1, newPage: 3);
      await controller.persistLastPage();

      // Re-create controller using same repository to verify persistence.
      final ReaderController reloaded = ReaderController(
        storageRepository: storage,
        feedbackService: feedback,
        pdfService: pdfService,
        enableBackgroundTimers: false,
      );
      await reloaded.initialize();
      await reloaded.openSamplePdf();
      final int? restoredPage = reloaded.handleDocumentLoaded(3);

      expect(restoredPage, 3);
      expect(reloaded.bookmarks, contains(2));
      expect(reloaded.notes.length, 1);
      expect(reloaded.highlights.length, 1);
      expect(reloaded.vocabulary, contains('Observability'));
      reloaded.dispose();
    });

    test('handles rapid page change flash and idle emoji transitions', () async {
      await controller.openSamplePdf();
      controller.handleDocumentLoaded(3);

      controller.handlePageChanged(oldPage: 1, newPage: 2);
      controller.handlePageChanged(oldPage: 2, newPage: 3);
      expect(controller.isFlashActive, isTrue);

      controller.startIdleEmoji();
      expect(controller.isIdleEmojiActive, isTrue);
      controller.advanceIdleEmojiSecond();
      controller.advanceIdleEmojiSecond();
      expect(controller.idleEmojiSeconds, 2);
      expect(feedback.emojiTransitionVibrations, greaterThanOrEqualTo(1));

      controller.clearPassiveEffects();
      expect(controller.isFlashActive, isFalse);
      expect(controller.isIdleEmojiActive, isFalse);
    });

    test('ticks reading seconds only while document is loaded', () async {
      controller.tickReadingSecond();
      expect(controller.stats.readingSeconds, 0);

      await controller.openSamplePdf();
      controller.tickReadingSecond();
      expect(controller.stats.readingSeconds, 1);
      expect(controller.stats.silverTokens, 1);
    });

    test('manages vocabulary, deletion, and auto-scroll state transitions', () async {
      await controller.openSamplePdf();
      controller.handleDocumentLoaded(3);

      await controller.addNote(selectedText: 'Cohesion', noteText: 'Keep cohesive');
      await controller.addHighlight(
        selectedText: 'Coupling',
        colorName: 'Green',
        colorValue: 0xFF69F0AE,
      );
      await controller.addVocabularyWord('Abstraction');
      await controller.addVocabularyWord('Abstraction');
      expect(controller.vocabulary, <String>['Abstraction']);

      await controller.removeVocabularyWord('Abstraction');
      await controller.deleteNote(controller.notes.first.id);
      await controller.deleteHighlight(controller.highlights.first.id);
      expect(controller.vocabulary, isEmpty);
      expect(controller.notes, isEmpty);
      expect(controller.highlights, isEmpty);

      controller.toggleAutoScroll(() {});
      expect(controller.isAutoScrolling, isTrue);
      controller.stopAutoScroll();
      expect(controller.isAutoScrolling, isFalse);
    });

    test('ALAC negative cases handle empty inputs and missing document safely', () async {
      expect(controller.extractLoadedDocumentText(), isEmpty);
      expect(controller.handleDocumentLoaded(0), isNull);

      await controller.openSamplePdf();
      await controller.addNote(selectedText: 'Empty test', noteText: '   ');
      await controller.addVocabularyWord('   ');
      expect(controller.notes, isEmpty);
      expect(controller.vocabulary, isEmpty);

      // Clamping out-of-range persisted page
      await storage.saveLastPage('Software_Engineering_Study_Sample.pdf', 999);
      await controller.openSamplePdf();
      expect(controller.handleDocumentLoaded(3), 3);
    });
  });

  group('SharedPrefsStorageRepository', () {
    test('persists and restores all domain collections accurately', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPrefsStorageRepository repo = SharedPrefsStorageRepository();
      final DateTime now = DateTime.utc(2026, 12, 22, 12, 0);

      const ReaderSettings settings = ReaderSettings(
        isDarkMode: true,
        languageCode: 'en',
        inactivityMinutes: 5,
        autoScrollSeconds: 15,
      );
      final List<StudyNote> notes = <StudyNote>[
        StudyNote(
          id: 'n1',
          selectedText: 'Cohesion',
          noteText: 'High cohesion improves maintainability.',
          page: 2,
          createdAt: now,
        ),
      ];
      final List<TextHighlight> highlights = <TextHighlight>[
        TextHighlight(
          id: 'h1',
          selectedText: 'Coupling',
          colorName: 'Yellow',
          colorValue: 0xFFFFEB3B,
          page: 1,
          createdAt: now,
        ),
      ];
      final List<RecentFile> recent = <RecentFile>[
        RecentFile(fileName: 'lecture.pdf', openedAt: now, totalPages: 10),
      ];

      await repo.saveSettings(settings);
      await repo.saveLastPage('lecture.pdf', 4);
      await repo.saveBookmarks('lecture.pdf', <int>{4, 1});
      await repo.saveNotes('lecture.pdf', notes);
      await repo.saveHighlights('lecture.pdf', highlights);
      await repo.saveVocabulary(<String>['Cohesion']);
      await repo.saveRecentFiles(recent);

      expect(await repo.loadSettings(), settings);
      expect(await repo.loadLastPage('lecture.pdf'), 4);
      expect(await repo.loadBookmarks('lecture.pdf'), <int>{1, 4});
      expect(await repo.loadNotes('lecture.pdf'), notes);
      expect(await repo.loadHighlights('lecture.pdf'), highlights);
      expect(await repo.loadVocabulary(), <String>['Cohesion']);
      expect(await repo.loadRecentFiles(), recent);
    });

    test('recovers gracefully from malformed JSON in SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.settingsKey: '{broken json',
        '${AppConstants.notesKeyPrefix}bad.pdf': 'not-a-json-list',
        '${AppConstants.highlightsKeyPrefix}bad.pdf': '{{{',
        AppConstants.recentFilesKey: '12345',
      });
      final SharedPrefsStorageRepository repo = SharedPrefsStorageRepository();

      expect(await repo.loadSettings(), const ReaderSettings());
      expect(await repo.loadNotes('bad.pdf'), isEmpty);
      expect(await repo.loadHighlights('bad.pdf'), isEmpty);
      expect(await repo.loadRecentFiles(), isEmpty);
    });
  });
}
