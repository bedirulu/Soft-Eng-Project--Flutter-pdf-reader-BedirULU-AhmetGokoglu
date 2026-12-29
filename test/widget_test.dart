import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_projesi/core/localization/app_localizations.dart';
import 'package:pdf_projesi/data/repositories/in_memory_storage_repository.dart';
import 'package:pdf_projesi/data/services/device_feedback_service.dart';
import 'package:pdf_projesi/data/services/pdf_picker_service.dart';
import 'package:pdf_projesi/main.dart';
import 'package:pdf_projesi/presentation/screens/speed_reader_screen.dart';
import 'package:pdf_projesi/presentation/widgets/selection_action_sheet.dart';

void main() {
  DevSecOpsReader buildTestApp({InMemoryStorageRepository? storage}) {
    return DevSecOpsReader(
      storageRepository: storage ?? InMemoryStorageRepository(),
      feedbackService: NoOpDeviceFeedbackService(),
      pdfService: DefaultPdfDocumentService(),
      enableBackgroundTimers: false,
    );
  }

  testWidgets('App shows title, folder button, and sample PDF demo action', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('PDF Okuyucu'), findsOneWidget);
    expect(find.byIcon(Icons.folder_open), findsOneWidget);
    expect(find.text('Örnek Çalışma PDF’i Aç (Demo)'), findsOneWidget);
  });

  testWidgets('Settings changes language and dark theme cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Türkçe'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Dark Theme'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    final MaterialApp app =
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);

    Navigator.of(tester.element(find.text('Settings'))).pop();
    await tester.pumpAndSettle();
    expect(find.text('PDF Reader'), findsOneWidget);
  });

  testWidgets(
    'Loading sample PDF enables reading mode, bookmarks, and workspace sheet',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Örnek Çalışma PDF’i Aç (Demo)'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.textContaining('PDF Okuyucu • Sayfa'), findsOneWidget);
      expect(find.byIcon(Icons.fullscreen), findsOneWidget);

      // Toggle Bookmark
      await tester.tap(find.byIcon(Icons.bookmark_border));
      await tester.pump();
      expect(find.byIcon(Icons.bookmark), findsOneWidget);

      // Enter & Exit Reading Mode (verifies DEF-01 fix)
      await tester.tap(find.byIcon(Icons.fullscreen));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Okuma Modundan Çık'), findsOneWidget);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Okuma Modundan Çık'), findsNothing);

      // Open Study Workspace Sheet and verify Bookmark + Export buttons
      await tester.tap(find.byIcon(Icons.dashboard_customize));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('TXT Dışa Aktar'), findsOneWidget);
      expect(find.text('CSV Dışa Aktar'), findsOneWidget);
      expect(find.text('Markdown Dışa Aktar'), findsOneWidget);
      expect(find.text('İşaretler'), findsOneWidget);
      expect(find.text('Sayfa 1'), findsOneWidget);
    },
  );

  testWidgets('Settings opens About & Feedback dialog cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hakkında & Geri Bildirim'));
    await tester.pumpAndSettle();

    expect(find.textContaining('PDF Okuyucu • v'), findsOneWidget);
    expect(find.text('GitHub Deposunu Aç'), findsOneWidget);
  });

  testWidgets('SpeedReaderScreen renders words and play/pause controls', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SpeedReaderScreen(
          text: 'Software Engineering Architecture Testing',
          l10n: AppLocalizations('en'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Speed Reading Mode'), findsOneWidget);
    expect(find.text('Word 1 / 4'), findsOneWidget);
    expect(find.text('Software'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('SelectionActionSheet exposes actions, color palette, and vocab callback', (
    WidgetTester tester,
  ) async {
    String? highlightedColor;
    bool vocabAdded = false;
    bool translateCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.blueGrey.shade900,
          body: SelectionActionSheet(
            selectedText: 'Modular Design',
            l10n: const AppLocalizations('en'),
            onTranslate: () => translateCalled = true,
            onSearch: () {},
            onTdk: () {},
            onAddNote: () {},
            onOpenAi: () {},
            onShare: () {},
            onHighlight: (String colorName, int _) => highlightedColor = colorName,
            onAddToVocabulary: () => vocabAdded = true,
          ),
        ),
      ),
    );

    expect(find.text('Translate'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('TDK'), findsOneWidget);
    expect(find.text('Highlight'), findsOneWidget);
    expect(find.text('Note'), findsOneWidget);
    expect(find.text('AI'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);

    await tester.tap(find.text('Translate'));
    expect(translateCalled, isTrue);

    await tester.tap(find.text('Highlight'));
    await tester.pumpAndSettle();
    expect(find.text('Pick Color:'), findsOneWidget);
    await tester.tap(find.text('Save Word'));
    expect(vocabAdded, isTrue);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('palette-app'),
        home: Scaffold(
          backgroundColor: Colors.blueGrey.shade900,
          body: SelectionActionSheet(
            key: const ValueKey<String>('palette-test'),
            selectedText: 'Modular Design',
            l10n: const AppLocalizations('en'),
            onTranslate: () {},
            onSearch: () {},
            onTdk: () {},
            onAddNote: () {},
            onOpenAi: () {},
            onShare: () {},
            onHighlight: (String colorName, int _) => highlightedColor = colorName,
            onAddToVocabulary: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Highlight'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CircleAvatar).first);
    expect(highlightedColor, 'Yellow');
  });
}
