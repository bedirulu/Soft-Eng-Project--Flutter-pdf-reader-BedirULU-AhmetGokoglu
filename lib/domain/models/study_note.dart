/// Represents a user note anchored to selected text and a PDF page.
class StudyNote {
  const StudyNote({
    required this.id,
    required this.selectedText,
    required this.noteText,
    required this.page,
    required this.createdAt,
  });

  final String id;
  final String selectedText;
  final String noteText;
  final int page;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'selectedText': selectedText,
        'noteText': noteText,
        'page': page,
        'createdAt': createdAt.toIso8601String(),
      };

  factory StudyNote.fromJson(Map<String, dynamic> json) => StudyNote(
        id: json['id'] as String? ?? '',
        selectedText: json['selectedText'] as String? ?? '',
        noteText: json['noteText'] as String? ?? '',
        page: json['page'] as int? ?? 1,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudyNote &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          selectedText == other.selectedText &&
          noteText == other.noteText &&
          page == other.page &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, selectedText, noteText, page, createdAt);
}
