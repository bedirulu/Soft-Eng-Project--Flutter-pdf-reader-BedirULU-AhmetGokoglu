/// Pure formatting, progress calculation, and RFC-4180 CSV helper functions.
abstract final class Formatters {
  /// Formats [totalSeconds] as `MM:SS`. Negative inputs clamp to `00:00`.
  static String formatDuration(int totalSeconds) {
    final int safeSeconds = totalSeconds < 0 ? 0 : totalSeconds;
    final int minutes = safeSeconds ~/ 60;
    final int remaining = safeSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remaining.toString().padLeft(2, '0')}';
  }

  /// Calculates normalized reading progress in `[0.0, 1.0]`.
  static double calculateReadingProgress(int activePage, int totalPages) {
    if (totalPages <= 0) {
      return 0.0;
    }
    if (totalPages == 1) {
      return 1.0;
    }
    return ((activePage - 1) / (totalPages - 1)).clamp(0.0, 1.0);
  }

  /// Builds the visual worm-and-book reading progress track.
  static String buildWormBookTrack(
    int activePage,
    int totalPages, {
    int steps = 20,
  }) {
    final double ratio = calculateReadingProgress(activePage, totalPages);
    final int position = (ratio * steps).round().clamp(0, steps);
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i <= steps; i++) {
      if (i == position) {
        sb.write('🐛');
      } else if (i == steps) {
        sb.write('📚');
      } else if (i < position) {
        sb.write('▫️');
      } else {
        sb.write('📄');
      }
    }
    return sb.toString();
  }

  /// Neutralizes spreadsheet formula injection prefixes (`=`, `+`, `-`, `@`,
  /// tab, or carriage return) by prepending a single quote before CSV export.
  static String neutralizeCsvFormula(String value) {
    if (value.isEmpty) {
      return value;
    }
    const String dangerousPrefixes = '=+-@\t\r';
    if (dangerousPrefixes.contains(value[0])) {
      return "'$value";
    }
    return value;
  }

  /// Escapes a field according to RFC 4180 so commas, quotes, and newlines
  /// never corrupt exported CSV files.
  static String escapeCsvField(String value) {
    final bool needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    final String escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// Sanitizes against CSV formula injection and applies RFC 4180 escaping.
  static String escapeSafeCsvField(String value) {
    return escapeCsvField(neutralizeCsvFormula(value));
  }
}
