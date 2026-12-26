import '../../domain/models/reader_settings.dart';
import '../../domain/models/recent_file.dart';
import '../../domain/models/study_note.dart';
import '../../domain/models/text_highlight.dart';
import '../../domain/repositories/reader_storage_repository.dart';

/// Deterministic in-memory [ReaderStorageRepository] used for isolated unit
/// and widget tests without touching platform storage.
class InMemoryStorageRepository implements ReaderStorageRepository {
  ReaderSettings _settings = const ReaderSettings();
  final Map<String, int> _lastPages = <String, int>{};
  final Map<String, Set<int>> _bookmarks = <String, Set<int>>{};
  final Map<String, List<StudyNote>> _notes = <String, List<StudyNote>>{};
  final Map<String, List<TextHighlight>> _highlights =
      <String, List<TextHighlight>>{};
  List<String> _vocabulary = <String>[];
  List<RecentFile> _recentFiles = <RecentFile>[];

  @override
  Future<ReaderSettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(ReaderSettings settings) async {
    _settings = settings;
  }

  @override
  Future<int?> loadLastPage(String fileName) async => _lastPages[fileName];

  @override
  Future<void> saveLastPage(String fileName, int page) async {
    _lastPages[fileName] = page;
  }

  @override
  Future<Set<int>> loadBookmarks(String fileName) async =>
      Set<int>.from(_bookmarks[fileName] ?? const <int>{});

  @override
  Future<void> saveBookmarks(String fileName, Set<int> bookmarks) async {
    _bookmarks[fileName] = Set<int>.from(bookmarks);
  }

  @override
  Future<List<StudyNote>> loadNotes(String fileName) async =>
      List<StudyNote>.from(_notes[fileName] ?? const <StudyNote>[]);

  @override
  Future<void> saveNotes(String fileName, List<StudyNote> notes) async {
    _notes[fileName] = List<StudyNote>.from(notes);
  }

  @override
  Future<List<TextHighlight>> loadHighlights(String fileName) async =>
      List<TextHighlight>.from(_highlights[fileName] ?? const <TextHighlight>[]);

  @override
  Future<void> saveHighlights(
    String fileName,
    List<TextHighlight> highlights,
  ) async {
    _highlights[fileName] = List<TextHighlight>.from(highlights);
  }

  @override
  Future<List<String>> loadVocabulary() async =>
      List<String>.from(_vocabulary);

  @override
  Future<void> saveVocabulary(List<String> vocabulary) async {
    _vocabulary = List<String>.from(vocabulary);
  }

  @override
  Future<List<RecentFile>> loadRecentFiles() async =>
      List<RecentFile>.from(_recentFiles);

  @override
  Future<void> saveRecentFiles(List<RecentFile> recentFiles) async {
    _recentFiles = List<RecentFile>.from(recentFiles);
  }
}
