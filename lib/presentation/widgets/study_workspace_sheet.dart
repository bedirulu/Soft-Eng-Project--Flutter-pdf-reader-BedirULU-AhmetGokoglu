import 'package:flutter/material.dart';

import '../../application/reader_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../domain/models/recent_file.dart';
import '../../domain/models/study_note.dart';
import '../../domain/models/text_highlight.dart';
import '../../domain/services/report_exporter.dart';

/// Auxiliary study workspace bottom sheet displaying bookmarks, highlights,
/// vocabulary, notes, recent files, and TXT/CSV/Markdown report exports.
class StudyWorkspaceSheet extends StatelessWidget {
  const StudyWorkspaceSheet({
    super.key,
    required this.controller,
    required this.onJumpToPage,
    required this.onSearchWord,
    required this.onCopyReport,
  });

  final ReaderController controller;
  final ValueChanged<int> onJumpToPage;
  final ValueChanged<String> onSearchWord;
  final void Function(ExportFormat format, String labelKey) onCopyReport;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final AppLocalizations l10n = controller.l10n;
        final List<int> sortedBookmarks = controller.bookmarks.toList()..sort();

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          builder: (BuildContext context, ScrollController scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                Text(
                  controller.activeFileName ?? l10n.t('noFileSelected'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.icon(
                      onPressed: () =>
                          onCopyReport(ExportFormat.txt, 'txtLabel'),
                      icon: const Icon(Icons.copy),
                      label: Text(l10n.t('exportTxt')),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          onCopyReport(ExportFormat.csv, 'csvLabel'),
                      icon: const Icon(Icons.table_chart),
                      label: Text(l10n.t('exportCsv')),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          onCopyReport(ExportFormat.markdown, 'mdLabel'),
                      icon: const Icon(Icons.description_outlined),
                      label: Text(l10n.t('exportMd')),
                    ),
                  ],
                ),
                const Divider(height: 28),
                Text(
                  l10n.t('bookmarks'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (sortedBookmarks.isEmpty)
                  ListTile(title: Text(l10n.t('noRecords')))
                else
                  ...sortedBookmarks.map(
                    (int page) => ListTile(
                      leading: const Icon(Icons.bookmark),
                      title: Text(
                        l10n.t('pagePrefix', <String, String>{'page': '$page'}),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.t('delete'),
                        onPressed: () => controller.toggleBookmark(page),
                      ),
                      onTap: () {
                        onJumpToPage(page);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                const Divider(height: 28),
                Text(
                  l10n.t('highlights'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (controller.highlights.isEmpty)
                  ListTile(title: Text(l10n.t('noRecords')))
                else
                  ...controller.highlights.reversed.map(
                    (TextHighlight item) => ListTile(
                      leading: CircleAvatar(
                        radius: 10,
                        backgroundColor: Color(item.colorValue),
                      ),
                      title: Text(item.selectedText),
                      subtitle: Text(
                        '${l10n.t('pagePrefix', <String, String>{'page': '${item.page}'})} • ${item.colorName}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.t('delete'),
                        onPressed: () => controller.deleteHighlight(item.id),
                      ),
                      onTap: () {
                        onJumpToPage(item.page);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                const Divider(height: 28),
                Text(
                  l10n.t('vocabulary'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (controller.vocabulary.isEmpty)
                  ListTile(title: Text(l10n.t('noRecords')))
                else
                  ...controller.vocabulary.map(
                    (String word) => ListTile(
                      leading: const Icon(Icons.translate),
                      title: Text(word),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.t('delete'),
                        onPressed: () => controller.removeVocabularyWord(word),
                      ),
                      onTap: () {
                        onSearchWord(word);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                const Divider(height: 28),
                Text(
                  l10n.t('notes'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (controller.notes.isEmpty)
                  ListTile(title: Text(l10n.t('noRecords')))
                else
                  ...controller.notes.reversed.map(
                    (StudyNote note) => ListTile(
                      leading: const Icon(Icons.note_alt_outlined),
                      title: Text(note.selectedText),
                      subtitle: Text(
                        '${l10n.t('pagePrefix', <String, String>{'page': '${note.page}'})} • ${note.noteText}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: l10n.t('delete'),
                        onPressed: () => controller.deleteNote(note.id),
                      ),
                      onTap: () {
                        onJumpToPage(note.page);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                const Divider(height: 28),
                Text(
                  l10n.t('recentFiles'),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (controller.recentFiles.isEmpty)
                  ListTile(title: Text(l10n.t('noRecords')))
                else
                  ...controller.recentFiles.map(
                    (RecentFile recent) => ListTile(
                      leading: const Icon(Icons.history),
                      title: Text(recent.fileName),
                      subtitle: Text(
                        recent.totalPages > 0
                            ? '${recent.openedAt.toLocal()} • ${recent.totalPages}p'
                            : recent.openedAt.toLocal().toString(),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
