import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';

/// Persisted user preferences for theme, language, inactivity alert, and scroll.
class ReaderSettings {
  const ReaderSettings({
    this.isDarkMode = false,
    this.languageCode = 'tr',
    this.inactivityMinutes = AppConstants.defaultInactivityMinutes,
    this.autoScrollSeconds = AppConstants.defaultAutoScrollSeconds,
  });

  final bool isDarkMode;
  final String languageCode;
  final int inactivityMinutes;
  final int autoScrollSeconds;

  ReaderSettings copyWith({
    bool? isDarkMode,
    String? languageCode,
    int? inactivityMinutes,
    int? autoScrollSeconds,
  }) {
    final String nextLang = languageCode ?? this.languageCode;
    final String validLang = AppLocalizations.supportedCodes.contains(nextLang)
        ? nextLang
        : 'tr';
    return ReaderSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      languageCode: validLang,
      inactivityMinutes: (inactivityMinutes ?? this.inactivityMinutes).clamp(
        AppConstants.minInactivityMinutes,
        AppConstants.maxInactivityMinutes,
      ),
      autoScrollSeconds: (autoScrollSeconds ?? this.autoScrollSeconds).clamp(
        AppConstants.minAutoScrollSeconds,
        AppConstants.maxAutoScrollSeconds,
      ),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'isDarkMode': isDarkMode,
        'languageCode': languageCode,
        'inactivityMinutes': inactivityMinutes,
        'autoScrollSeconds': autoScrollSeconds,
      };

  factory ReaderSettings.fromJson(Map<String, dynamic> json) {
    return const ReaderSettings().copyWith(
      isDarkMode: json['isDarkMode'] as bool?,
      languageCode: json['languageCode'] as String?,
      inactivityMinutes: json['inactivityMinutes'] as int?,
      autoScrollSeconds: json['autoScrollSeconds'] as int?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReaderSettings &&
          runtimeType == other.runtimeType &&
          isDarkMode == other.isDarkMode &&
          languageCode == other.languageCode &&
          inactivityMinutes == other.inactivityMinutes &&
          autoScrollSeconds == other.autoScrollSeconds;

  @override
  int get hashCode => Object.hash(
        isDarkMode,
        languageCode,
        inactivityMinutes,
        autoScrollSeconds,
      );
}
