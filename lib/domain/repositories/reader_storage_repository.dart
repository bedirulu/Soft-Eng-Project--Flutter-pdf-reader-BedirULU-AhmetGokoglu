import '../models/reader_settings.dart';
import '../models/recent_file.dart';
import '../models/study_note.dart';
import '../models/text_highlight.dart';

/// Persistence contract separating domain/application logic from storage
/// implementation details (Dependency Inversion Principle).
abstract interface class ReaderStorageRepository {
  Future<ReaderSettings> loadSettings();
  Future<void> saveSettings(ReaderSettings settings);

  Future<int?> loadLastPage(String fileName);
  Future<void> saveLastPage(String fileName, int page);

  Future<Set<int>> loadBookmarks(String fileName);
  Future<void> saveBookmarks(String fileName, Set<int> bookmarks);

  Future<List<StudyNote>> loadNotes(String fileName);
  Future<void> saveNotes(String fileName, List<StudyNote> notes);

  Future<List<TextHighlight>> loadHighlights(String fileName);
  Future<void> saveHighlights(
    String fileName,
    List<TextHighlight> highlights,
  );

  Future<List<String>> loadVocabulary();
  Future<void> saveVocabulary(List<String> vocabulary);

  Future<List<RecentFile>> loadRecentFiles();
  Future<void> saveRecentFiles(List<RecentFile> recentFiles);
}
