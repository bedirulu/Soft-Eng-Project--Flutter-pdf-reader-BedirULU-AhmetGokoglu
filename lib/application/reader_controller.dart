import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/localization/app_localizations.dart';
import '../data/services/device_feedback_service.dart';
import '../data/services/pdf_picker_service.dart';
import '../domain/models/reader_settings.dart';
import '../domain/models/reading_stats.dart';
import '../domain/models/recent_file.dart';
import '../domain/models/study_note.dart';
import '../domain/models/text_highlight.dart';
import '../domain/repositories/reader_storage_repository.dart';
import '../domain/services/report_exporter.dart';

/// Central application controller implementing the Observer pattern via
/// [ChangeNotifier] to coordinate PDF state, study tools, timers, and storage.
class ReaderController extends ChangeNotifier {
  ReaderController({
    required ReaderStorageRepository storageRepository,
    required DeviceFeedbackService feedbackService,
    required PdfDocumentService pdfService,
    bool enableBackgroundTimers = true,
  })  : _storage = storageRepository,
        _feedback = feedbackService,
        _pdfService = pdfService,
        _enableBackgroundTimers = enableBackgroundTimers;

  final ReaderStorageRepository _storage;
  final DeviceFeedbackService _feedback;
  final PdfDocumentService _pdfService;
  final bool _enableBackgroundTimers;

  ReaderSettings _settings = const ReaderSettings();
  ReadingStats _stats = const ReadingStats();

  Uint8List? _pdfBytes;
  String? _activeFileName;
  int? _pendingSavedPage;

  bool _isReadingMode = false;
  bool _isAutoScrolling = false;
  bool _isFlashActive = false;
  bool _isIdleEmojiActive = false;
  bool _isWakelockActive = false;
  bool _isDisposed = false;

  String _idleEmoji = AppConstants.idleEmojiTimeline[0] ?? '🙂';
  int _idleEmojiSeconds = 0;

  DateTime _lastInteractionAt = DateTime.now();
  DateTime? _lastPageTransitionAt;

  final Set<int> _bookmarks = <int>{};
  final List<StudyNote> _notes = <StudyNote>[];
  final List<TextHighlight> _highlights = <TextHighlight>[];
  final List<String> _vocabulary = <String>[];
  final List<RecentFile> _recentFiles = <RecentFile>[];

  Timer? _inactivityTimer;
  Timer? _readingSessionTimer;
  Timer? _autoScrollTimer;
  Timer? _flashOffTimer;
  Timer? _idleEmojiTimer;
  Timer? _screenWakeTimer;
  StreamSubscription<double>? _motionSubscription;
  VoidCallback? _onAutoScrollAdvance;

  // Read-only state getters
  ReaderSettings get settings => _settings;
  ReadingStats get stats => _stats;
  AppLocalizations get l10n => AppLocalizations(_settings.languageCode);

  Uint8List? get pdfBytes => _pdfBytes;
  bool get hasDocument => _pdfBytes != null;
  String? get activeFileName => _activeFileName;
  int? get pendingSavedPage => _pendingSavedPage;

  bool get isReadingMode => _isReadingMode;
  bool get isAutoScrolling => _isAutoScrolling;
  bool get isFlashActive => _isFlashActive;
  bool get isIdleEmojiActive => _isIdleEmojiActive;
  String get idleEmoji => _idleEmoji;
  int get idleEmojiSeconds => _idleEmojiSeconds;

  Set<int> get bookmarks => Set<int>.unmodifiable(_bookmarks);
  List<StudyNote> get notes => List<StudyNote>.unmodifiable(_notes);
  List<TextHighlight> get highlights =>
      List<TextHighlight>.unmodifiable(_highlights);
  List<String> get vocabulary => List<String>.unmodifiable(_vocabulary);
  List<RecentFile> get recentFiles =>
      List<RecentFile>.unmodifiable(_recentFiles);

  /// Loads persisted settings, vocabulary, and recent files, and starts
  /// motion monitoring.
  Future<void> initialize() async {
    _settings = await _storage.loadSettings();
    _vocabulary
      ..clear()
      ..addAll(await _storage.loadVocabulary());
    _recentFiles
      ..clear()
      ..addAll(await _storage.loadRecentFiles());

    if (_enableBackgroundTimers) {
      _startMotionListener();
    }
    _safeNotify();
  }

  /// Opens a file picker and loads the selected PDF if available.
  Future<bool> pickAndOpenPdf() async {
    final PickedPdfDocument? picked = await _pdfService.pickPdf();
    if (picked == null) {
      return false;
    }
    await openPdfBytes(bytes: picked.bytes, fileName: picked.fileName);
    return true;
  }

  /// Generates and opens the built-in multi-page sample study PDF.
  Future<void> openSamplePdf() async {
    final Uint8List sampleBytes = _pdfService.buildSampleStudyPdf();
    await openPdfBytes(
      bytes: sampleBytes,
      fileName: 'Software_Engineering_Study_Sample.pdf',
    );
  }

  /// Loads raw PDF bytes into the active reading session and restores saved
  /// bookmarks, notes, highlights, and last read page.
  Future<void> openPdfBytes({
    required Uint8List bytes,
    required String fileName,
  }) async {
    _resetSessionState();
    _pdfBytes = bytes;
    _activeFileName = fileName;

    _pendingSavedPage = await _storage.loadLastPage(fileName);
    _bookmarks
      ..clear()
      ..addAll(await _storage.loadBookmarks(fileName));
    _notes
      ..clear()
      ..addAll(await _storage.loadNotes(fileName));
    _highlights
      ..clear()
      ..addAll(await _storage.loadHighlights(fileName));

    await _recordRecentFile(fileName);
    recordInteraction();
    if (_enableBackgroundTimers) {
      _startReadingSessionTimer();
    }
    _safeNotify();
  }

  /// Called once the PDF viewer finishes parsing pages and returns page count.
  /// Returns the target restored page if a previous page was persisted.
  int? handleDocumentLoaded(int totalPages) {
    _stats = _stats.copyWith(totalPages: totalPages);
    final String? fileName = _activeFileName;
    if (fileName != null) {
      unawaited(_recordRecentFile(fileName, totalPages: totalPages));
    }
    final int? candidate = _pendingSavedPage;
    _pendingSavedPage = null;
    _safeNotify();
    if (candidate != null && totalPages > 0) {
      return candidate.clamp(1, totalPages);
    }
    return null;
  }

  /// Updates active page, triggers fast-scroll flash if pages jump rapidly,
  /// and persists reading progress.
  void handlePageChanged({required int oldPage, required int newPage}) {
    final DateTime now = DateTime.now();
    if (!_isAutoScrolling && _lastPageTransitionAt != null) {
      final int elapsedMs =
          now.difference(_lastPageTransitionAt!).inMilliseconds;
      final int pageDelta = (newPage - oldPage).abs();
      if (pageDelta >= 1 && elapsedMs < AppConstants.fastScrollThresholdMs) {
        triggerFlash();
      }
    }
    _lastPageTransitionAt = now;
    _stats = _stats.copyWith(activePage: newPage);
    _resetScreenWakeTimer();
    unawaited(persistLastPage());
    _safeNotify();
  }

  Future<void> persistLastPage() async {
    final String? fileName = _activeFileName;
    if (fileName == null || _stats.totalPages <= 0) {
      return;
    }
    await _storage.saveLastPage(fileName, _stats.activePage);
  }

  void toggleReadingMode() {
    setReadingMode(!_isReadingMode);
  }

  void setReadingMode(bool enabled) {
    if (_isReadingMode == enabled) {
      return;
    }
    _isReadingMode = enabled;
    _safeNotify();
  }

  Future<void> toggleTheme() async {
    await updateSettings(_settings.copyWith(isDarkMode: !_settings.isDarkMode));
  }

  Future<void> setLanguage(String languageCode) async {
    await updateSettings(_settings.copyWith(languageCode: languageCode));
  }

  Future<void> setInactivityMinutes(int minutes) async {
    await updateSettings(_settings.copyWith(inactivityMinutes: minutes));
    _resetInactivityTimer();
  }

  Future<void> setAutoScrollSeconds(int seconds) async {
    await updateSettings(_settings.copyWith(autoScrollSeconds: seconds));
    if (_isAutoScrolling && _onAutoScrollAdvance != null) {
      _startAutoScrollTimer(_onAutoScrollAdvance!);
    }
  }

  Future<void> updateSettings(ReaderSettings nextSettings) async {
    if (_settings == nextSettings) {
      return;
    }
    _settings = nextSettings;
    await _storage.saveSettings(_settings);
    _safeNotify();
  }

  /// Toggles bookmark for [page] (defaults to active page) and persists it.
  Future<void> toggleBookmark([int? page]) async {
    final int targetPage = page ?? _stats.activePage;
    if (_bookmarks.contains(targetPage)) {
      _bookmarks.remove(targetPage);
    } else {
      _bookmarks.add(targetPage);
    }
    final String? fileName = _activeFileName;
    if (fileName != null) {
      await _storage.saveBookmarks(fileName, _bookmarks);
    }
    _safeNotify();
  }

  Future<void> addNote({
    required String selectedText,
    required String noteText,
  }) async {
    final String cleanNote = noteText.trim();
    if (cleanNote.isEmpty) {
      return;
    }
    final StudyNote entry = StudyNote(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      selectedText: selectedText.trim(),
      noteText: cleanNote,
      page: _stats.activePage,
      createdAt: DateTime.now(),
    );
    _notes.add(entry);
    final String? fileName = _activeFileName;
    if (fileName != null) {
      await _storage.saveNotes(fileName, _notes);
    }
    _safeNotify();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((StudyNote note) => note.id == id);
    final String? fileName = _activeFileName;
    if (fileName != null) {
      await _storage.saveNotes(fileName, _notes);
    }
    _safeNotify();
  }

  Future<void> addHighlight({
    required String selectedText,
    required String colorName,
    required int colorValue,
  }) async {
    final TextHighlight entry = TextHighlight(
      id: '${DateTime.now().microsecondsSinceEpoch}',
      selectedText: selectedText.trim(),
      colorName: colorName,
      colorValue: colorValue,
      page: _stats.activePage,
      createdAt: DateTime.now(),
    );
    _highlights.add(entry);
    final String? fileName = _activeFileName;
    if (fileName != null) {
      await _storage.saveHighlights(fileName, _highlights);
    }
    _safeNotify();
  }

  Future<void> deleteHighlight(String id) async {
    _highlights.removeWhere((TextHighlight item) => item.id == id);
    final String? fileName = _activeFileName;
    if (fileName != null) {
      await _storage.saveHighlights(fileName, _highlights);
    }
    _safeNotify();
  }

  Future<void> addVocabularyWord(String word) async {
    final String clean = word.trim();
    if (clean.isEmpty || _vocabulary.contains(clean)) {
      return;
    }
    _vocabulary.add(clean);
    await _storage.saveVocabulary(_vocabulary);
    _safeNotify();
  }

  Future<void> removeVocabularyWord(String word) async {
    _vocabulary.remove(word);
    await _storage.saveVocabulary(_vocabulary);
    _safeNotify();
  }

  /// Extracts text from the loaded PDF bytes for RSVP speed reading.
  String extractLoadedDocumentText() {
    final Uint8List? bytes = _pdfBytes;
    if (bytes == null) {
      return '';
    }
    return _pdfService.extractText(bytes);
  }

  /// Generates a study report in [format].
  String exportReport(ExportFormat format) {
    return ReportExporter.export(
      format: format,
      fileName: _activeFileName,
      bookmarks: _bookmarks,
      vocabulary: _vocabulary,
      notes: _notes,
      highlights: _highlights,
      l10n: l10n,
    );
  }

  /// Records any user pointer/scroll interaction, clearing idle effects.
  void recordInteraction() {
    _lastInteractionAt = DateTime.now();
    _resetScreenWakeTimer();
    stopIdleEmoji();
    _resetInactivityTimer();
  }

  void toggleAutoScroll(VoidCallback onAdvancePage) {
    _isAutoScrolling = !_isAutoScrolling;
    if (_isAutoScrolling) {
      _onAutoScrollAdvance = onAdvancePage;
      clearPassiveEffects();
      _startAutoScrollTimer(onAdvancePage);
    } else {
      _autoScrollTimer?.cancel();
      _resetInactivityTimer();
    }
    _safeNotify();
  }

  void stopAutoScroll() {
    if (!_isAutoScrolling) {
      return;
    }
    _isAutoScrolling = false;
    _autoScrollTimer?.cancel();
    _resetInactivityTimer();
    _safeNotify();
  }

  /// Clears active inactivity and visual alert effects when switching modes
  /// or resetting a reading session.
  void clearPassiveEffects() {
    _inactivityTimer?.cancel();
    _flashOffTimer?.cancel();
    _isFlashActive = false;
    stopIdleEmoji();
    _safeNotify();
  }

  /// Advances active reading time by one second (also directly testable).
  void tickReadingSecond() {
    if (!hasDocument) {
      return;
    }
    final Duration inactivityLimit = Duration(
      minutes: _settings.inactivityMinutes,
    );
    final bool isActiveReading =
        _isAutoScrolling ||
        DateTime.now().difference(_lastInteractionAt) < inactivityLimit;
    if (!isActiveReading) {
      return;
    }
    _stats = _stats.tickOneSecond();
    _safeNotify();
  }

  /// Triggers the brief fast-scroll visual warning flash.
  void triggerFlash() {
    _flashOffTimer?.cancel();
    _isFlashActive = true;
    _safeNotify();
    if (_enableBackgroundTimers) {
      _flashOffTimer = Timer(AppConstants.flashDuration, () {
        _isFlashActive = false;
        _safeNotify();
      });
    }
  }

  void startIdleEmoji() {
    if (_isIdleEmojiActive) {
      return;
    }
    _idleEmojiTimer?.cancel();
    _isIdleEmojiActive = true;
    _idleEmojiSeconds = 0;
    _idleEmoji = AppConstants.idleEmojiTimeline[0] ?? '🙂';
    _safeNotify();

    if (_enableBackgroundTimers) {
      _idleEmojiTimer = Timer.periodic(const Duration(seconds: 1), (
        Timer timer,
      ) {
        if (_isDisposed || !_isIdleEmojiActive) {
          timer.cancel();
          return;
        }
        advanceIdleEmojiSecond();
        if (_idleEmojiSeconds >= AppConstants.maxIdleTimelineSecond) {
          timer.cancel();
        }
      });
    }
  }

  /// Advances the idle emoji animation timeline by one second.
  void advanceIdleEmojiSecond() {
    final int nextSecond = _idleEmojiSeconds + 1;
    final int threshold = AppConstants.idleEmojiTimeline.keys
        .where((int sec) => sec <= nextSecond)
        .fold<int>(0, (int prev, int sec) => sec > prev ? sec : prev);
    final String nextEmoji =
        AppConstants.idleEmojiTimeline[threshold] ?? _idleEmoji;
    final bool changed = nextEmoji != _idleEmoji;

    _idleEmojiSeconds = nextSecond;
    _idleEmoji = nextEmoji;
    _safeNotify();

    if (changed) {
      unawaited(
        _feedback.triggerEmojiTransitionVibration(intense: nextSecond >= 50),
      );
    }
  }

  void stopIdleEmoji() {
    _idleEmojiTimer?.cancel();
    if (!_isIdleEmojiActive) {
      return;
    }
    _isIdleEmojiActive = false;
    _idleEmojiSeconds = 0;
    _idleEmoji = AppConstants.idleEmojiTimeline[0] ?? '🙂';
    _safeNotify();
  }

  Future<void> _recordRecentFile(String fileName, {int totalPages = 0}) async {
    _recentFiles.removeWhere((RecentFile item) => item.fileName == fileName);
    _recentFiles.insert(
      0,
      RecentFile(
        fileName: fileName,
        openedAt: DateTime.now(),
        totalPages: totalPages,
      ),
    );
    if (_recentFiles.length > AppConstants.maxRecentFiles) {
      _recentFiles.removeRange(AppConstants.maxRecentFiles, _recentFiles.length);
    }
    await _storage.saveRecentFiles(_recentFiles);
  }

  void _resetSessionState() {
    _readingSessionTimer?.cancel();
    _autoScrollTimer?.cancel();
    _isAutoScrolling = false;
    _isReadingMode = false;
    _stats = const ReadingStats();
    _lastPageTransitionAt = null;
    clearPassiveEffects();
  }

  void _startMotionListener() {
    _motionSubscription?.cancel();
    _motionSubscription = _feedback.motionMagnitudeStream().listen((
      double magnitude,
    ) {
      if (_isIdleEmojiActive && magnitude > AppConstants.shakeThreshold) {
        stopIdleEmoji();
      }
    });
  }

  void _resetScreenWakeTimer() {
    if (!_enableBackgroundTimers || !hasDocument) {
      return;
    }
    _screenWakeTimer?.cancel();
    if (!_isWakelockActive) {
      _isWakelockActive = true;
      unawaited(_feedback.enableWakelock());
    }
    _screenWakeTimer = Timer(AppConstants.screenWakeDuration, () {
      if (_isWakelockActive) {
        _isWakelockActive = false;
        unawaited(_feedback.disableWakelock());
      }
    });
  }

  void _resetInactivityTimer() {
    if (!_enableBackgroundTimers) {
      return;
    }
    _inactivityTimer?.cancel();
    if (!hasDocument) {
      return;
    }
    _inactivityTimer = Timer(
      Duration(minutes: _settings.inactivityMinutes),
      _triggerInactivityAlert,
    );
  }

  Future<void> _triggerInactivityAlert() async {
    if (_isDisposed || !hasDocument) {
      return;
    }
    await _feedback.triggerInactivityVibration();
    startIdleEmoji();
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(
      AppConstants.inactivityRepeatDuration,
      _triggerInactivityAlert,
    );
  }

  void _startReadingSessionTimer() {
    _readingSessionTimer?.cancel();
    _readingSessionTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => tickReadingSecond(),
    );
  }

  void _startAutoScrollTimer(VoidCallback onAdvancePage) {
    _autoScrollTimer?.cancel();
    if (!_enableBackgroundTimers) {
      return;
    }
    _autoScrollTimer = Timer.periodic(
      Duration(seconds: _settings.autoScrollSeconds),
      (Timer timer) {
        if (_isDisposed || !_isAutoScrolling || !hasDocument) {
          timer.cancel();
          return;
        }
        if (_stats.totalPages <= 0) {
          return;
        }
        if (_stats.activePage >= _stats.totalPages) {
          stopAutoScroll();
          return;
        }
        onAdvancePage();
      },
    );
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(persistLastPage());
    _screenWakeTimer?.cancel();
    if (_isWakelockActive) {
      _isWakelockActive = false;
      unawaited(_feedback.disableWakelock());
    }
    _inactivityTimer?.cancel();
    _readingSessionTimer?.cancel();
    _autoScrollTimer?.cancel();
    _flashOffTimer?.cancel();
    _idleEmojiTimer?.cancel();
    _motionSubscription?.cancel();
    super.dispose();
  }
}
