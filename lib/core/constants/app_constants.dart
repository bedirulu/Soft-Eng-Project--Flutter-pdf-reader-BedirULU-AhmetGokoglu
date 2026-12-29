/// Application-wide constants, storage key prefixes, and timing defaults.
abstract final class AppConstants {
  static const String appVersion = '1.1.0';
  static const String repositoryUrl =
      'https://github.com/bedirulu/Soft-Eng-Project--Flutter-pdf-reader-BedirULU-AhmetGokoglu';

  // Persistence key prefixes and keys
  static const String lastPageKeyPrefix = 'son_sayfa_';
  static const String bookmarksKeyPrefix = 'yer_imleri_v1_';
  static const String notesKeyPrefix = 'notlar_v1_';
  static const String highlightsKeyPrefix = 'isaretler_v1_';
  static const String vocabularyKey = 'kelime_defteri_v1';
  static const String recentFilesKey = 'son_dosyalar_v1';
  static const String settingsKey = 'reader_settings_v1';

  // Timing & interaction defaults
  static const int defaultInactivityMinutes = 3;
  static const int minInactivityMinutes = 1;
  static const int maxInactivityMinutes = 10;

  static const int defaultAutoScrollSeconds = 12;
  static const int minAutoScrollSeconds = 5;
  static const int maxAutoScrollSeconds = 25;

  static const Duration inactivityRepeatDuration = Duration(seconds: 45);
  static const Duration screenWakeDuration = Duration(minutes: 15);
  static const Duration flashDuration = Duration(milliseconds: 220);
  static const Duration selectionConfirmDelay = Duration(milliseconds: 900);
  static const int fastScrollThresholdMs = 450;
  static const double shakeThreshold = 14.0;
  static const int maxRecentFiles = 10;
  static const int maxIdleTimelineSecond = 81;

  // RSVP speed reader bounds (WPM)
  static const double minSpeedReaderWpm = 100;
  static const double maxSpeedReaderWpm = 700;
  static const double defaultSpeedReaderWpm = 220;

  // Secure coding & input bounds
  static const int maxPromptSourceLength = 1500;
  static const Set<String> allowedWebSchemes = <String>{'http', 'https'};

  /// Timed emoji progression displayed during prolonged user inactivity.
  static const Map<int, String> idleEmojiTimeline = <int, String>{
    0: '🤨',
    2: '🧐',
    4: '🥸',
    6: '🤩',
    8: '🫣',
    10: '🤗',
    12: '🫣',
    14: '🤗',
    16: '🫵',
    18: '🥱',
    20: '😴',
    22: '🤤',
    24: '😪',
    26: '😮‍💨',
    28: '🙋',
    30: '😛',
    32: '😝',
    34: '😜',
    36: '🤪',
    38: '😏',
    40: '😵‍💫',
    42: '🥴',
    44: '👻',
    46: '💩',
    48: '🤡',
    50: '🫵',
    52: '👎',
    54: '😈',
    56: '👾',
    58: '👾👾👾👾',
    60: '🤨',
    62: '😡',
    64: '😈',
    66: '🔥📚',
    70: '📚🔥',
    72: '🔥📚',
    74: '✂️📚',
    76: '🗑️🗑️',
    78: '🧹🧹',
    80: '📄',
    81: '😴',
  };
}
