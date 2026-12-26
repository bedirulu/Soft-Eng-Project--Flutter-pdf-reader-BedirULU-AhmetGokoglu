/// Snapshot of active reading session metrics and gamification counters.
class ReadingStats {
  const ReadingStats({
    this.readingSeconds = 0,
    this.silverTokens = 0,
    this.goldTokens = 0,
    this.activePage = 1,
    this.totalPages = 0,
  });

  final int readingSeconds;
  final int silverTokens;
  final int goldTokens;
  final int activePage;
  final int totalPages;

  ReadingStats copyWith({
    int? readingSeconds,
    int? silverTokens,
    int? goldTokens,
    int? activePage,
    int? totalPages,
  }) {
    return ReadingStats(
      readingSeconds: readingSeconds ?? this.readingSeconds,
      silverTokens: silverTokens ?? this.silverTokens,
      goldTokens: goldTokens ?? this.goldTokens,
      activePage: activePage ?? this.activePage,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  /// Advances active reading time by one second, incrementing silver every
  /// second and gold every completed 60-second interval.
  ReadingStats tickOneSecond() {
    final int nextSeconds = readingSeconds + 1;
    final int nextGold =
        nextSeconds % 60 == 0 ? goldTokens + 1 : goldTokens;
    return copyWith(
      readingSeconds: nextSeconds,
      silverTokens: silverTokens + 1,
      goldTokens: nextGold,
    );
  }
}
