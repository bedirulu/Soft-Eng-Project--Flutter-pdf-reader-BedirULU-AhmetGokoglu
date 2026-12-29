import 'package:flutter_test/flutter_test.dart';
import 'package:pdf_projesi/core/constants/app_constants.dart';
import 'package:pdf_projesi/core/localization/app_localizations.dart';
import 'package:pdf_projesi/core/utils/formatters.dart';
import 'package:pdf_projesi/domain/models/reader_settings.dart';
import 'package:pdf_projesi/domain/models/reading_stats.dart';
import 'package:pdf_projesi/domain/models/recent_file.dart';
import 'package:pdf_projesi/domain/models/study_note.dart';
import 'package:pdf_projesi/domain/models/text_highlight.dart';

void main() {
  group('Formatters', () {
    test('formatDuration handles negative, zero, and multi-minute values', () {
      expect(Formatters.formatDuration(-5), '00:00');
      expect(Formatters.formatDuration(0), '00:00');
      expect(Formatters.formatDuration(9), '00:09');
      expect(Formatters.formatDuration(65), '01:05');
      expect(Formatters.formatDuration(3661), '61:01');
    });

    test('calculateReadingProgress handles edge cases and clamps', () {
      expect(Formatters.calculateReadingProgress(1, 0), 0.0);
      expect(Formatters.calculateReadingProgress(1, 1), 1.0);
      expect(Formatters.calculateReadingProgress(1, 5), 0.0);
      expect(Formatters.calculateReadingProgress(3, 5), 0.5);
      expect(Formatters.calculateReadingProgress(5, 5), 1.0);
      expect(Formatters.calculateReadingProgress(99, 5), 1.0);
    });

    test('buildWormBookTrack positions worm and book markers correctly', () {
      final String start = Formatters.buildWormBookTrack(1, 5, steps: 4);
      final String end = Formatters.buildWormBookTrack(5, 5, steps: 4);
      expect(start.startsWith('🐛'), isTrue);
      expect(start.endsWith('📚'), isTrue);
      expect(end.endsWith('🐛'), isTrue);
    });

    test('escapeCsvField applies RFC 4180 quoting for commas, quotes, newlines', () {
      expect(Formatters.escapeCsvField('plain'), 'plain');
      expect(Formatters.escapeCsvField('hello, world'), '"hello, world"');
      expect(Formatters.escapeCsvField('say "hi"'), '"say ""hi"""');
      expect(Formatters.escapeCsvField('line1\nline2'), '"line1\nline2"');
    });

    test('escapeSafeCsvField neutralizes spreadsheet formula injection', () {
      expect(Formatters.neutralizeCsvFormula('=1+1'), "'=1+1");
      expect(Formatters.neutralizeCsvFormula('+SUM(A1)'), "'+SUM(A1)");
      expect(Formatters.neutralizeCsvFormula('-10'), "'-10");
      expect(Formatters.neutralizeCsvFormula('@cmd'), "'@cmd");
      expect(Formatters.neutralizeCsvFormula('\ttab'), "'\ttab");
      expect(Formatters.neutralizeCsvFormula('\rcr'), "'\rcr");
      expect(Formatters.escapeSafeCsvField('=HYPERLINK("x","y")'), '"\'=HYPERLINK(""x"",""y"")"');
      expect(Formatters.escapeSafeCsvField('safe text'), 'safe text');
    });

    test('AppConstants bounds are internally consistent', () {
      expect(AppConstants.minSpeedReaderWpm, lessThan(AppConstants.defaultSpeedReaderWpm));
      expect(AppConstants.defaultSpeedReaderWpm, lessThan(AppConstants.maxSpeedReaderWpm));
      expect(AppConstants.minInactivityMinutes, lessThan(AppConstants.maxInactivityMinutes));
      expect(AppConstants.minAutoScrollSeconds, lessThan(AppConstants.maxAutoScrollSeconds));
      expect(AppConstants.maxPromptSourceLength, greaterThan(100));
    });
  });

  group('Domain Models', () {
    test('StudyNote serializes and deserializes identically', () {
      final DateTime now = DateTime.utc(2026, 12, 22, 11, 30);
      final StudyNote note = StudyNote(
        id: 'n1',
        selectedText: 'Dependency Inversion',
        noteText: 'High-level modules depend on abstractions.',
        page: 2,
        createdAt: now,
      );
      final StudyNote restored = StudyNote.fromJson(note.toJson());
      expect(restored, equals(note));
    });

    test('TextHighlight serializes and deserializes identically', () {
      final DateTime now = DateTime.utc(2026, 12, 22, 11, 35);
      final TextHighlight highlight = TextHighlight(
        id: 'h1',
        selectedText: 'Zero Trust',
        colorName: 'Sarı',
        colorValue: 0xFFFFEB3B,
        page: 3,
        createdAt: now,
      );
      final TextHighlight restored = TextHighlight.fromJson(highlight.toJson());
      expect(restored, equals(highlight));
    });

    test('RecentFile serializes and deserializes identically', () {
      final DateTime now = DateTime.utc(2026, 12, 22, 11, 40);
      final RecentFile recent = RecentFile(
        fileName: 'lecture_notes.pdf',
        openedAt: now,
        totalPages: 12,
      );
      final RecentFile restored = RecentFile.fromJson(recent.toJson());
      expect(restored, equals(recent));
    });

    test('ReaderSettings clamps bounds and validates language codes', () {
      final ReaderSettings clamped = const ReaderSettings().copyWith(
        inactivityMinutes: 99,
        autoScrollSeconds: 1,
        languageCode: 'xx',
        isDarkMode: true,
      );
      expect(clamped.inactivityMinutes, 10);
      expect(clamped.autoScrollSeconds, 5);
      expect(clamped.languageCode, 'tr');
      expect(clamped.isDarkMode, isTrue);

      final ReaderSettings restored = ReaderSettings.fromJson(clamped.toJson());
      expect(restored, equals(clamped));
    });

    test('ReadingStats awards silver per second and gold every 60 seconds', () {
      ReadingStats stats = const ReadingStats();
      for (int i = 0; i < 60; i++) {
        stats = stats.tickOneSecond();
      }
      expect(stats.readingSeconds, 60);
      expect(stats.silverTokens, 60);
      expect(stats.goldTokens, 1);
    });
  });

  group('AppLocalizations', () {
    test('resolves translations and substitutes parameters', () {
      const AppLocalizations tr = AppLocalizations('tr');
      const AppLocalizations en = AppLocalizations('en');
      const AppLocalizations es = AppLocalizations('es');

      expect(tr.t('title'), 'PDF Okuyucu');
      expect(en.t('title'), 'PDF Reader');
      expect(es.t('title'), 'Lector PDF');
      expect(
        en.t('pageCounter', <String, String>{'current': '2', 'total': '5'}),
        'Page 2/5',
      );
    });
  });
}
