/// Represents a color-coded text highlight recorded on a PDF page.
class TextHighlight {
  const TextHighlight({
    required this.id,
    required this.selectedText,
    required this.colorName,
    required this.colorValue,
    required this.page,
    required this.createdAt,
  });

  final String id;
  final String selectedText;
  final String colorName;
  final int colorValue;
  final int page;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'selectedText': selectedText,
        'colorName': colorName,
        'colorValue': colorValue,
        'page': page,
        'createdAt': createdAt.toIso8601String(),
      };

  factory TextHighlight.fromJson(Map<String, dynamic> json) => TextHighlight(
        id: json['id'] as String? ?? '',
        selectedText: json['selectedText'] as String? ?? '',
        colorName: json['colorName'] as String? ?? 'Sarı',
        colorValue: json['colorValue'] as int? ?? 0xFFFFEB3B,
        page: json['page'] as int? ?? 1,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TextHighlight &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          selectedText == other.selectedText &&
          colorName == other.colorName &&
          colorValue == other.colorValue &&
          page == other.page &&
          createdAt == other.createdAt;

  @override
  int get hashCode =>
      Object.hash(id, selectedText, colorName, colorValue, page, createdAt);
}
