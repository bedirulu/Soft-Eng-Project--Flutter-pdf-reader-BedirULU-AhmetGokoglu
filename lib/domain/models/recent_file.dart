/// Metadata entry for recently opened PDF documents.
class RecentFile {
  const RecentFile({
    required this.fileName,
    required this.openedAt,
    this.totalPages = 0,
  });

  final String fileName;
  final DateTime openedAt;
  final int totalPages;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'fileName': fileName,
        'openedAt': openedAt.toIso8601String(),
        'totalPages': totalPages,
      };

  factory RecentFile.fromJson(Map<String, dynamic> json) => RecentFile(
        fileName: json['fileName'] as String? ?? '',
        openedAt: DateTime.tryParse(json['openedAt'] as String? ?? '') ??
            DateTime.now(),
        totalPages: json['totalPages'] as int? ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecentFile &&
          runtimeType == other.runtimeType &&
          fileName == other.fileName &&
          openedAt == other.openedAt &&
          totalPages == other.totalPages;

  @override
  int get hashCode => Object.hash(fileName, openedAt, totalPages);
}
