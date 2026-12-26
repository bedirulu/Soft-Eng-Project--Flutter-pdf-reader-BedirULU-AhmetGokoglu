enum AiActionType { explain, summarize, discuss }

enum AiProvider { chatGpt, gemini }

/// Builds structured prompts and external lookup URLs for selected PDF passages.
abstract final class AiPromptBuilder {
  /// Builds an instructional prompt tailored to [action] and [languageCode].
  static String buildPrompt(
    String selectedText,
    AiActionType action, {
    String languageCode = 'tr',
  }) {
    final String clean = selectedText.trim();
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
    final String encoded = Uri.encodeQueryComponent(prompt);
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
    final String encoded = Uri.encodeComponent(text.trim());
    return Uri.parse(
      'https://translate.google.com/?sl=$sourceLang&tl=$targetLang&text=$encoded&op=translate',
    );
  }

  static Uri buildSearchUri(String text, {String languageCode = 'tr'}) {
    final String suffix = switch (languageCode) {
      'en' => 'meaning',
      'es' => 'qué es',
      _ => 'nedir',
    };
    final String query = Uri.encodeQueryComponent('${text.trim()} $suffix');
    return Uri.parse('https://www.google.com/search?q=$query');
  }

  static Uri buildTdkUri(String text) {
    final String query = Uri.encodeQueryComponent(text.trim());
    return Uri.parse('https://sozluk.gov.tr/?ara=$query');
  }
}
