import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/models/reader_settings.dart';
import '../../domain/models/recent_file.dart';
import '../../domain/models/study_note.dart';
import '../../domain/models/text_highlight.dart';
import '../../domain/repositories/reader_storage_repository.dart';

/// Persists application settings, per-document reading position, bookmarks,
/// notes, highlights, vocabulary, and recent files using [SharedPreferences].
class SharedPrefsStorageRepository implements ReaderStorageRepository {
  SharedPrefsStorageRepository({SharedPreferences? prefs}) : _prefs = prefs;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  @override
  Future<ReaderSettings> loadSettings() async {
    final SharedPreferences prefs = await _instance();
    final String? raw = prefs.getString(AppConstants.settingsKey);
    if (raw == null || raw.isEmpty) {
      return const ReaderSettings();
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return ReaderSettings.fromJson(decoded);
      }
    } catch (_) {}
    return const ReaderSettings();
  }

  @override
  Future<void> saveSettings(ReaderSettings settings) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setString(
      AppConstants.settingsKey,
      jsonEncode(settings.toJson()),
    );
  }

  @override
  Future<int?> loadLastPage(String fileName) async {
    final SharedPreferences prefs = await _instance();
    return prefs.getInt('${AppConstants.lastPageKeyPrefix}$fileName');
  }

  @override
  Future<void> saveLastPage(String fileName, int page) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setInt('${AppConstants.lastPageKeyPrefix}$fileName', page);
  }

  @override
  Future<Set<int>> loadBookmarks(String fileName) async {
    final SharedPreferences prefs = await _instance();
    final List<String>? items = prefs.getStringList(
      '${AppConstants.bookmarksKeyPrefix}$fileName',
    );
    if (items == null) {
      return <int>{};
    }
    return items.map(int.tryParse).whereType<int>().toSet();
  }

  @override
  Future<void> saveBookmarks(String fileName, Set<int> bookmarks) async {
    final SharedPreferences prefs = await _instance();
    final List<String> serialized =
        (bookmarks.toList()..sort()).map((int page) => '$page').toList();
    await prefs.setStringList(
      '${AppConstants.bookmarksKeyPrefix}$fileName',
      serialized,
    );
  }

  @override
  Future<List<StudyNote>> loadNotes(String fileName) async {
    final SharedPreferences prefs = await _instance();
    final String? raw = prefs.getString(
      '${AppConstants.notesKeyPrefix}$fileName',
    );
    return _decodeList<StudyNote>(raw, StudyNote.fromJson);
  }

  @override
  Future<void> saveNotes(String fileName, List<StudyNote> notes) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setString(
      '${AppConstants.notesKeyPrefix}$fileName',
      jsonEncode(notes.map((StudyNote n) => n.toJson()).toList()),
    );
  }

  @override
  Future<List<TextHighlight>> loadHighlights(String fileName) async {
    final SharedPreferences prefs = await _instance();
    final String? raw = prefs.getString(
      '${AppConstants.highlightsKeyPrefix}$fileName',
    );
    return _decodeList<TextHighlight>(raw, TextHighlight.fromJson);
  }

  @override
  Future<void> saveHighlights(
    String fileName,
    List<TextHighlight> highlights,
  ) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setString(
      '${AppConstants.highlightsKeyPrefix}$fileName',
      jsonEncode(highlights.map((TextHighlight h) => h.toJson()).toList()),
    );
  }

  @override
  Future<List<String>> loadVocabulary() async {
    final SharedPreferences prefs = await _instance();
    return prefs.getStringList(AppConstants.vocabularyKey) ?? <String>[];
  }

  @override
  Future<void> saveVocabulary(List<String> vocabulary) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setStringList(AppConstants.vocabularyKey, vocabulary);
  }

  @override
  Future<List<RecentFile>> loadRecentFiles() async {
    final SharedPreferences prefs = await _instance();
    final String? raw = prefs.getString(AppConstants.recentFilesKey);
    return _decodeList<RecentFile>(raw, RecentFile.fromJson);
  }

  @override
  Future<void> saveRecentFiles(List<RecentFile> recentFiles) async {
    final SharedPreferences prefs = await _instance();
    await prefs.setString(
      AppConstants.recentFilesKey,
      jsonEncode(recentFiles.map((RecentFile f) => f.toJson()).toList()),
    );
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) {
      return <T>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List<dynamic>) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(fromJson)
            .toList();
      }
    } catch (_) {}
    return <T>[];
  }
}
