import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../application/reader_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../data/services/external_link_service.dart';
import '../../domain/services/prompt_builder.dart';
import '../../domain/services/report_exporter.dart';
import '../screens/in_app_web_screen.dart';
import '../screens/speed_reader_screen.dart';
import '../widgets/ai_action_sheet.dart';
import '../widgets/pdf_search_dialog.dart';
import '../widgets/reading_overlays.dart';
import '../widgets/reading_status_bar.dart';
import '../widgets/selection_action_sheet.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/study_workspace_sheet.dart';

/// Main application screen hosting the PDF viewer, toolbar actions,
/// study workspace, overlays, and status bar.
class ReaderHomeScreen extends StatefulWidget {
  const ReaderHomeScreen({
    super.key,
    required this.controller,
    required this.externalLinkService,
  });

  final ReaderController controller;
  final ExternalLinkService externalLinkService;

  @override
  State<ReaderHomeScreen> createState() => _ReaderHomeScreenState();
}

class _ReaderHomeScreenState extends State<ReaderHomeScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  final TextEditingController _searchController = TextEditingController();

  PdfTextSearchResult? _searchResult;
  Timer? _selectionDelayTimer;
  String? _pendingSelectionText;
  bool _isSelectionSheetOpen = false;

  ReaderController get _controller => widget.controller;

  @override
  void dispose() {
    _selectionDelayTimer?.cancel();
    _searchController.dispose();
    _pdfController.dispose();
    super.dispose();
  }

  Future<void> _openExternalUri(
    Uri uri, {
    bool preferInAppWebView = true,
  }) async {
    await widget.externalLinkService.openUri(
      context,
      uri,
      preferInAppWebView: preferInAppWebView,
      inAppWebViewBuilder: (BuildContext ctx, Uri targetUri) async {
        await Navigator.of(ctx).push(
          MaterialPageRoute<void>(
            builder: (_) => InAppWebScreen(
              url: targetUri,
              title: targetUri.host,
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickPdf() async {
    await _controller.pickAndOpenPdf();
    _searchResult?.clear();
  }

  Future<void> _openSamplePdf() async {
    await _controller.openSamplePdf();
    _searchResult?.clear();
  }

  Future<void> _launchAiPrompt({
    required String selectedText,
    required AiProvider provider,
    required AiActionType action,
  }) async {
    final String prompt = AiPromptBuilder.buildPrompt(
      selectedText,
      action,
      languageCode: _controller.settings.languageCode,
    );
    final Uri uri = AiPromptBuilder.buildAiUri(prompt, provider);

    if (provider == AiProvider.gemini) {
      await Clipboard.setData(ClipboardData(text: prompt));
    }

    await _openExternalUri(uri, preferInAppWebView: true);

    if (provider == AiProvider.gemini && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_controller.l10n.t('geminiCopied'))),
      );
    }
  }

  Future<void> _shareSelectedText(String selectedText) async {
    final AppLocalizations l10n = _controller.l10n;
    final String source =
        _controller.activeFileName ?? l10n.t('pdfQuoteSource');
    final String payload =
        '"$selectedText"\n\n${l10n.t('quoteSourceLine', <String, String>{'source': source})}';
    await widget.externalLinkService.shareText(
      text: payload,
      subject: source,
    );
  }

  Future<void> _openSpeedReader() async {
    if (!_controller.hasDocument || !mounted) {
      return;
    }
    final String extracted = _controller.extractLoadedDocumentText();
    if (extracted.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_controller.l10n.t('noExtractableText'))),
      );
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SpeedReaderScreen(
          text: extracted,
          l10n: _controller.l10n,
        ),
      ),
    );
  }

  void _runSearch() {
    final String query = _searchController.text.trim();
    if (query.isEmpty) {
      return;
    }
    setState(() {
      _searchResult = _pdfController.searchText(query);
    });
  }

  void _openSearchDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => PdfSearchDialog(
        controller: _searchController,
        l10n: _controller.l10n,
        onSearch: _runSearch,
        onPrevious: () => _searchResult?.previousInstance(),
        onNext: () => _searchResult?.nextInstance(),
        onClear: () => _searchResult?.clear(),
      ),
    );
  }

  Future<void> _openAddNoteDialog(String selectedText) async {
    final TextEditingController noteController = TextEditingController();
    final AppLocalizations l10n = _controller.l10n;
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(l10n.t('addNoteTitle')),
          content: TextField(
            controller: noteController,
            maxLines: 3,
            decoration: InputDecoration(hintText: l10n.t('addNoteHint')),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.t('cancel')),
            ),
            FilledButton(
              onPressed: () async {
                await _controller.addNote(
                  selectedText: selectedText,
                  noteText: noteController.text,
                );
                if (dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: Text(l10n.t('save')),
            ),
          ],
        );
      },
    );
    noteController.dispose();
  }

  void _openAiMenu(String selectedText) {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => AiActionSheet(
        l10n: _controller.l10n,
        onSelectAction: (AiProvider provider, AiActionType action) {
          _launchAiPrompt(
            selectedText: selectedText,
            provider: provider,
            action: action,
          );
        },
      ),
    );
  }

  Future<void> _copyReport(ExportFormat format, String labelKey) async {
    final String content = _controller.exportReport(format);
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) {
      return;
    }
    final AppLocalizations l10n = _controller.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.t('copiedToClipboard', <String, String>{
            'label': l10n.t(labelKey),
          }),
        ),
      ),
    );
  }

  void _openWorkspaceSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StudyWorkspaceSheet(
        controller: _controller,
        onJumpToPage: _pdfController.jumpToPage,
        onSearchWord: (String word) {
          _searchController.text = word;
          _runSearch();
        },
        onCopyReport: _copyReport,
      ),
    );
  }

  void _openSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(
        controller: _controller,
        onOpenRepo: () {
          _openExternalUri(
            Uri.parse(AppConstants.repositoryUrl),
            preferInAppWebView: false,
          );
        },
      ),
    );
  }

  void _openSelectionSheet(String selectedText) {
    if (_isSelectionSheetOpen) {
      return;
    }
    _isSelectionSheetOpen = true;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.blueGrey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SelectionActionSheet(
        selectedText: selectedText,
        l10n: _controller.l10n,
        onTranslate: () {
          _controller.addVocabularyWord(selectedText);
          _openExternalUri(
            AiPromptBuilder.buildTranslateUri(
              selectedText,
              targetLang: _controller.settings.languageCode,
            ),
          );
        },
        onSearch: () {
          _openExternalUri(
            AiPromptBuilder.buildSearchUri(
              selectedText,
              languageCode: _controller.settings.languageCode,
            ),
          );
        },
        onTdk: () {
          _openExternalUri(AiPromptBuilder.buildTdkUri(selectedText));
        },
        onAddNote: () => _openAddNoteDialog(selectedText),
        onOpenAi: () => _openAiMenu(selectedText),
        onShare: () => _shareSelectedText(selectedText),
        onHighlight: (String colorName, int colorValue) {
          _controller.addHighlight(
            selectedText: selectedText,
            colorName: colorName,
            colorValue: colorValue,
          );
        },
        onAddToVocabulary: () {
          _controller.addVocabularyWord(selectedText);
        },
      ),
    ).whenComplete(() {
      _isSelectionSheetOpen = false;
    });
  }

  void _toggleAutoScroll() {
    _controller.toggleAutoScroll(() {
      _pdfController.jumpToPage(_controller.stats.activePage + 1);
    });
  }

  List<Widget> _buildAppBarActions(
    BuildContext context,
    bool compact,
    AppLocalizations l10n,
  ) {
    final Color iconColor = Theme.of(context).colorScheme.onSurface;
    final bool hasDoc = _controller.hasDocument;
    final bool isBookmarked =
        _controller.bookmarks.contains(_controller.stats.activePage);

    if (compact) {
      return <Widget>[
        IconButton(
          icon: Icon(Icons.folder_open, color: iconColor),
          tooltip: l10n.t('tooltipPickPdf'),
          onPressed: _pickPdf,
        ),
        IconButton(
          icon: Icon(Icons.dashboard_customize, color: iconColor),
          tooltip: l10n.t('tooltipWorkspace'),
          onPressed: _openWorkspaceSheet,
        ),
        PopupMenuButton<String>(
          icon: Icon(Icons.more_vert, color: iconColor),
          onSelected: (String value) {
            switch (value) {
              case 'search':
                _openSearchDialog();
              case 'bookmark':
                _controller.toggleBookmark();
              case 'reading':
                _controller.toggleReadingMode();
              case 'theme':
                _controller.toggleTheme();
              case 'speed':
                _openSpeedReader();
              case 'autoscroll':
                _toggleAutoScroll();
              case 'settings':
                _openSettingsSheet();
            }
          },
          itemBuilder: (_) => <PopupMenuEntry<String>>[
            PopupMenuItem<String>(
              value: 'search',
              enabled: hasDoc,
              child: Text(l10n.t('tooltipSearch')),
            ),
            PopupMenuItem<String>(
              value: 'bookmark',
              enabled: hasDoc,
              child: Text(l10n.t('tooltipBookmark')),
            ),
            PopupMenuItem<String>(
              value: 'reading',
              enabled: hasDoc,
              child: Text(l10n.t('tooltipReadingMode')),
            ),
            PopupMenuItem<String>(
              value: 'speed',
              enabled: hasDoc,
              child: Text(l10n.t('tooltipSpeedRead')),
            ),
            PopupMenuItem<String>(
              value: 'autoscroll',
              enabled: hasDoc,
              child: Text(l10n.t('tooltipAutoScroll')),
            ),
            const PopupMenuDivider(),
            PopupMenuItem<String>(
              value: 'theme',
              child: Text(l10n.t('tooltipTheme')),
            ),
            PopupMenuItem<String>(
              value: 'settings',
              child: Text(l10n.t('tooltipSettings')),
            ),
          ],
        ),
      ];
    }

    return <Widget>[
      IconButton(
        icon: Icon(Icons.folder_open, color: iconColor),
        tooltip: l10n.t('tooltipPickPdf'),
        onPressed: _pickPdf,
      ),
      IconButton(
        icon: Icon(Icons.search, color: iconColor),
        tooltip: l10n.t('tooltipSearch'),
        onPressed: hasDoc ? _openSearchDialog : null,
      ),
      IconButton(
        icon: Icon(
          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
          color: iconColor,
        ),
        tooltip: l10n.t('tooltipBookmark'),
        onPressed: hasDoc ? () => _controller.toggleBookmark() : null,
      ),
      IconButton(
        icon: Icon(Icons.fullscreen, color: iconColor),
        tooltip: l10n.t('tooltipReadingMode'),
        onPressed: hasDoc ? _controller.toggleReadingMode : null,
      ),
      IconButton(
        icon: Icon(
          _controller.settings.isDarkMode
              ? Icons.light_mode_outlined
              : Icons.dark_mode_outlined,
          color: iconColor,
        ),
        tooltip: l10n.t('tooltipTheme'),
        onPressed: _controller.toggleTheme,
      ),
      IconButton(
        icon: Icon(Icons.speed, color: iconColor),
        tooltip: l10n.t('tooltipSpeedRead'),
        onPressed: hasDoc ? _openSpeedReader : null,
      ),
      IconButton(
        icon: Icon(Icons.dashboard_customize, color: iconColor),
        tooltip: l10n.t('tooltipWorkspace'),
        onPressed: _openWorkspaceSheet,
      ),
      IconButton(
        icon: Icon(
          _controller.isAutoScrolling ? Icons.pause_circle : Icons.play_circle,
          color: iconColor,
        ),
        tooltip: l10n.t('tooltipAutoScroll'),
        onPressed: hasDoc ? _toggleAutoScroll : null,
      ),
      IconButton(
        icon: Icon(Icons.settings, color: iconColor),
        tooltip: l10n.t('tooltipSettings'),
        onPressed: _openSettingsSheet,
      ),
    ];
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.picture_as_pdf_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _pickPdf,
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    l10n.t('selectPdf'),
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey[700],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 15,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: _openSamplePdf,
                  icon: const Icon(Icons.auto_stories_outlined),
                  label: Text(l10n.t('loadSamplePdf')),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.t('samplePdfDesc'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (BuildContext context, _) {
        final AppLocalizations l10n = _controller.l10n;
        final ColorScheme colors = Theme.of(context).colorScheme;
        final Uint8List? bytes = _controller.pdfBytes;
        final bool isCompact = MediaQuery.sizeOf(context).width < 640;

        final Widget mainContent = bytes == null
            ? _buildEmptyState(context, l10n)
            : SfPdfViewer.memory(
                bytes,
                key: ObjectKey(bytes),
                controller: _pdfController,
                enableTextSelection: true,
                onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                  final int? restoredPage = _controller.handleDocumentLoaded(
                    details.document.pages.count,
                  );
                  if (restoredPage != null) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _controller.hasDocument) {
                        _pdfController.jumpToPage(restoredPage);
                      }
                    });
                  }
                },
                onPageChanged: (PdfPageChangedDetails details) {
                  _controller.handlePageChanged(
                    oldPage: details.oldPageNumber,
                    newPage: details.newPageNumber,
                  );
                },
                onTextSelectionChanged:
                    (PdfTextSelectionChangedDetails details) {
                  final String? selected = details.selectedText?.trim();
                  if (selected == null || selected.isEmpty) {
                    _pendingSelectionText = null;
                    _selectionDelayTimer?.cancel();
                    return;
                  }
                  _pendingSelectionText = selected;
                  _selectionDelayTimer?.cancel();
                  _selectionDelayTimer = Timer(
                    AppConstants.selectionConfirmDelay,
                    () {
                      if (!mounted || _isSelectionSheetOpen) {
                        return;
                      }
                      final String? text = _pendingSelectionText;
                      if (text != null && text.isNotEmpty) {
                        _pdfController.clearSelection();
                        _openSelectionSheet(text);
                      }
                    },
                  );
                },
              );

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => _controller.recordInteraction(),
          onPointerMove: (_) => _controller.recordInteraction(),
          onPointerSignal: (_) => _controller.recordInteraction(),
          child: Scaffold(
            backgroundColor: colors.surface,
            appBar: _controller.isReadingMode
                ? null
                : AppBar(
                    title: Text(
                      _controller.activeFileName == null
                          ? l10n.t('title')
                          : l10n.t('pageHeader', <String, String>{
                              'title': l10n.t('title'),
                              'page': '${_controller.stats.activePage}',
                            }),
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    centerTitle: !isCompact,
                    backgroundColor: colors.surfaceContainerHighest,
                    actions: _buildAppBarActions(context, isCompact, l10n),
                  ),
            body: Stack(
              children: <Widget>[
                Positioned.fill(child: mainContent),
                if (_controller.isIdleEmojiActive)
                  IdleEmojiOverlay(
                    emoji: _controller.idleEmoji,
                    seconds: _controller.idleEmojiSeconds,
                  ),
                if (_controller.isFlashActive)
                  FlashOverlay(visible: _controller.isFlashActive),
              ],
            ),
            bottomNavigationBar: ! _controller.hasDocument
                ? null
                : ReadingStatusBar(
                    stats: _controller.stats,
                    l10n: l10n,
                  ),
            floatingActionButton: _controller.isReadingMode
                ? FloatingActionButton.extended(
                    onPressed: () => _controller.setReadingMode(false),
                    label: Text(l10n.t('exitReadingMode')),
                    icon: const Icon(Icons.fullscreen_exit),
                  )
                : null,
          ),
        );
      },
    );
  }
}
