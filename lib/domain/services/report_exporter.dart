import '../../core/localization/app_localizations.dart';
import '../../core/utils/formatters.dart';
import '../models/study_note.dart';
import '../models/text_highlight.dart';

enum ExportFormat { txt, csv, markdown }

/// Generates portable study reports in TXT, RFC-4180 CSV, or Markdown formats.
abstract final class ReportExporter {
  static String export({
    required ExportFormat format,
    required String? fileName,
    required Set<int> bookmarks,
    required List<String> vocabulary,
    required List<StudyNote> notes,
    required List<TextHighlight> highlights,
    required AppLocalizations l10n,
    DateTime? exportedAt,
  }) {
    final DateTime timestamp = exportedAt ?? DateTime.now();
    switch (format) {
      case ExportFormat.txt:
        return _buildTxt(
          fileName: fileName,
          bookmarks: bookmarks,
          vocabulary: vocabulary,
          notes: notes,
          highlights: highlights,
          l10n: l10n,
          timestamp: timestamp,
        );
      case ExportFormat.csv:
        return _buildCsv(
          bookmarks: bookmarks,
          vocabulary: vocabulary,
          notes: notes,
          highlights: highlights,
        );
      case ExportFormat.markdown:
        return _buildMarkdown(
          fileName: fileName,
          bookmarks: bookmarks,
          vocabulary: vocabulary,
          notes: notes,
          highlights: highlights,
          l10n: l10n,
          timestamp: timestamp,
        );
    }
  }

  static String _buildTxt({
    required String? fileName,
    required Set<int> bookmarks,
    required List<String> vocabulary,
    required List<StudyNote> notes,
    required List<TextHighlight> highlights,
    required AppLocalizations l10n,
    required DateTime timestamp,
  }) {
    final StringBuffer sb = StringBuffer()
      ..writeln('${l10n.t('title')} Export')
      ..writeln('File: ${fileName ?? l10n.t('noFileSelected')}')
      ..writeln('Date: ${timestamp.toIso8601String()}')
      ..writeln('');

    sb.writeln('[${l10n.t('bookmarks')}]');
    for (final int page in bookmarks.toList()..sort()) {
      sb.writeln('- ${l10n.t('pagePrefix', {'page': '$page'})}');
    }
    sb.writeln('');

    sb.writeln('[${l10n.t('vocabulary')}]');
    for (final String word in vocabulary) {
      sb.writeln('- $word');
    }
    sb.writeln('');

    sb.writeln('[${l10n.t('notes')}]');
    for (final StudyNote note in notes) {
      sb.writeln(
        '- ${l10n.t('pagePrefix', {'page': '${note.page}'})} | '
        '${note.selectedText} | ${note.noteText}',
      );
    }
    sb.writeln('');

    sb.writeln('[${l10n.t('highlights')}]');
    for (final TextHighlight highlight in highlights) {
      sb.writeln(
        '- ${l10n.t('pagePrefix', {'page': '${highlight.page}'})} | '
        '${highlight.selectedText} | ${highlight.colorName}',
      );
    }

    return sb.toString();
  }

  static String _buildCsv({
    required Set<int> bookmarks,
    required List<String> vocabulary,
    required List<StudyNote> notes,
    required List<TextHighlight> highlights,
  }) {
    final StringBuffer sb = StringBuffer()..writeln('type,page,text,detail');

    for (final int page in bookmarks.toList()..sort()) {
      sb.writeln('bookmark,$page,,');
    }
    for (final String word in vocabulary) {
      sb.writeln('vocabulary,,${Formatters.escapeSafeCsvField(word)},');
    }
    for (final StudyNote note in notes) {
      sb.writeln(
        'note,${note.page},'
        '${Formatters.escapeSafeCsvField(note.selectedText)},'
        '${Formatters.escapeSafeCsvField(note.noteText)}',
      );
    }
    for (final TextHighlight highlight in highlights) {
      sb.writeln(
        'highlight,${highlight.page},'
        '${Formatters.escapeSafeCsvField(highlight.selectedText)},'
        '${Formatters.escapeSafeCsvField(highlight.colorName)}',
      );
    }

    return sb.toString();
  }

  static String _buildMarkdown({
    required String? fileName,
    required Set<int> bookmarks,
    required List<String> vocabulary,
    required List<StudyNote> notes,
    required List<TextHighlight> highlights,
    required AppLocalizations l10n,
    required DateTime timestamp,
  }) {
    final StringBuffer sb = StringBuffer()
      ..writeln('# ${l10n.t('title')} — Study Report')
      ..writeln('')
      ..writeln('- **File:** ${fileName ?? l10n.t('noFileSelected')}')
      ..writeln('- **Exported:** ${timestamp.toIso8601String()}')
      ..writeln('');

    sb.writeln('## ${l10n.t('bookmarks')}');
    if (bookmarks.isEmpty) {
      sb.writeln('_${l10n.t('noRecords')}_');
    } else {
      for (final int page in bookmarks.toList()..sort()) {
        sb.writeln('- ${l10n.t('pagePrefix', {'page': '$page'})}');
      }
    }
    sb.writeln('');

    sb.writeln('## ${l10n.t('vocabulary')}');
    if (vocabulary.isEmpty) {
      sb.writeln('_${l10n.t('noRecords')}_');
    } else {
      for (final String word in vocabulary) {
        sb.writeln('- `$word`');
      }
    }
    sb.writeln('');

    sb.writeln('## ${l10n.t('notes')}');
    if (notes.isEmpty) {
      sb.writeln('_${l10n.t('noRecords')}_');
    } else {
      for (final StudyNote note in notes) {
        sb.writeln(
          '- **${l10n.t('pagePrefix', {'page': '${note.page}'})}** — '
          '> "${note.selectedText}"  \n  ${note.noteText}',
        );
      }
    }
    sb.writeln('');

    sb.writeln('## ${l10n.t('highlights')}');
    if (highlights.isEmpty) {
      sb.writeln('_${l10n.t('noRecords')}_');
    } else {
      for (final TextHighlight h in highlights) {
        sb.writeln(
          '- **${l10n.t('pagePrefix', {'page': '${h.page}'})}** '
          '(${h.colorName}): "${h.selectedText}"',
        );
      }
    }

    return sb.toString();
  }
}
