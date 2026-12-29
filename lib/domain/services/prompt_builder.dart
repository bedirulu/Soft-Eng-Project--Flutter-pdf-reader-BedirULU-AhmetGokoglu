import '../../core/constants/app_constants.dart';

enum AiActionType { explain, summarize, discuss }

enum AiProvider { chatGpt, gemini }

/// Builds structured prompts and external lookup URLs for selected PDF passages.
/// Enforces input length bounds and parameter encoding for safe URL handling.
abstract final class AiPromptBuilder {
  static final RegExp _langCodePattern = RegExp(r'^[a-zA-Z]{2,8}(-[a-zA-Z]{2,4})?$');

  /// Normalizes and bounds external query/prompt text to prevent excessively
  /// long URLs or resource exhaustion when users select huge passages.
  static String truncateForQuery(
    String rawText, {
    int maxLength = AppConstants.maxPromptSourceLength,
  }) {
    final String clean = rawText.trim();
    if (clean.length <= maxLength) {
      return clean;
    }
    return clean.substring(0, maxLength).trimRight();
  }

  /// Validates whether [uri] uses an allowed web scheme (`http` or `https`).
  static bool isAllowedWebUri(Uri uri) {
    return AppConstants.allowedWebSchemes.contains(uri.scheme.toLowerCase());
  }

  /// Builds an instructional prompt tailored to [action] and [languageCode].
  static String buildPrompt(
    String selectedText,
    AiActionType action, {
    String languageCode = 'tr',
  }) {
    final String clean = truncateForQuery(selectedText);
    switch (languageCode) {
      case 'en':
        switch (action) {
          case AiActionType.explain:
            return 'Explain the following passage in plain, clear language:\n\n"$clean"';
          case AiActionType.summarize:
            return 'Summarize the following passage into concise bullet points:\n\n"$clean"';
          case AiActionType.discuss:
            return 'Discuss this passage with me: state the main idea first, then share key takeaways:\n\n"$clean"';
        }
      case 'es':
        switch (action) {
          case AiActionType.explain:
            return 'Explica el siguiente texto con un lenguaje claro y sencillo:\n\n"$clean"';
          case AiActionType.summarize:
            return 'Resume el siguiente texto en puntos breves:\n\n"$clean"';
          case AiActionType.discuss:
            return 'Conversemos sobre este texto; dime primero la idea principal y luego coméntalo:\n\n"$clean"';
        }
      case 'tr':
      default:
        switch (action) {
          case AiActionType.explain:
            return 'Aşağıdaki metni sade bir dille açıkla:\n\n"$clean"';
          case AiActionType.summarize:
            return 'Aşağıdaki metni kısa maddeler halinde özetle:\n\n"$clean"';
          case AiActionType.discuss:
            return 'Bu metin hakkında benimle sohbet eder gibi konuş, önce ana fikri söyle sonra yorumla:\n\n"$clean"';
        }
    }
  }

  /// Returns the target web URL for launching [provider] with [prompt].
  static Uri buildAiUri(String prompt, AiProvider provider) {
    final String encoded = Uri.encodeQueryComponent(
      truncateForQuery(prompt, maxLength: AppConstants.maxPromptSourceLength + 200),
    );
    switch (provider) {
      case AiProvider.chatGpt:
        return Uri.parse('https://chatgpt.com/?q=$encoded');
      case AiProvider.gemini:
        return Uri.parse('https://gemini.google.com/app?q=$encoded');
    }
  }

  static Uri buildTranslateUri(
    String text, {
    String sourceLang = 'auto',
    String targetLang = 'tr',
  }) {
    final String safeSource = _langCodePattern.hasMatch(sourceLang)
        ? sourceLang.toLowerCase()
        : 'auto';
    final String safeTarget = _langCodePattern.hasMatch(targetLang)
        ? targetLang.toLowerCase()
        : 'tr';
    final String encoded = Uri.encodeComponent(truncateForQuery(text));
    return Uri.parse(
      'https://translate.google.com/?sl=$safeSource&tl=$safeTarget&text=$encoded&op=translate',
    );
  }

  static Uri buildSearchUri(String text, {String languageCode = 'tr'}) {
    final String suffix = switch (languageCode) {
      'en' => 'meaning',
      'es' => 'qué es',
      _ => 'nedir',
    };
    final String query = Uri.encodeQueryComponent(
      '${truncateForQuery(text)} $suffix',
    );
    return Uri.parse('https://www.google.com/search?q=$query');
  }

  static Uri buildTdkUri(String text) {
    final String query = Uri.encodeQueryComponent(truncateForQuery(text));
    return Uri.parse('https://sozluk.gov.tr/?ara=$query');
  }
}
