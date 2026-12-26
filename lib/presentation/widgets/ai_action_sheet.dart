import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../domain/services/prompt_builder.dart';

/// Bottom sheet offering ChatGPT and Gemini study prompt presets.
class AiActionSheet extends StatelessWidget {
  const AiActionSheet({
    super.key,
    required this.l10n,
    required this.onSelectAction,
  });

  final AppLocalizations l10n;
  final void Function(AiProvider provider, AiActionType action) onSelectAction;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.t('aiActionTitle'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: <Widget>[
                _buildActionBtn(
                  context,
                  'ChatGPT • ${l10n.t('aiExplain')}',
                  AiProvider.chatGpt,
                  AiActionType.explain,
                ),
                _buildActionBtn(
                  context,
                  'ChatGPT • ${l10n.t('aiSummarize')}',
                  AiProvider.chatGpt,
                  AiActionType.summarize,
                ),
                _buildActionBtn(
                  context,
                  'ChatGPT • ${l10n.t('aiDiscuss')}',
                  AiProvider.chatGpt,
                  AiActionType.discuss,
                ),
                _buildActionBtn(
                  context,
                  'Gemini • ${l10n.t('aiExplain')}',
                  AiProvider.gemini,
                  AiActionType.explain,
                ),
                _buildActionBtn(
                  context,
                  'Gemini • ${l10n.t('aiSummarize')}',
                  AiProvider.gemini,
                  AiActionType.summarize,
                ),
                _buildActionBtn(
                  context,
                  'Gemini • ${l10n.t('aiDiscuss')}',
                  AiProvider.gemini,
                  AiActionType.discuss,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionBtn(
    BuildContext context,
    String label,
    AiProvider provider,
    AiActionType action,
  ) {
    return FilledButton.tonal(
      onPressed: () {
        Navigator.pop(context);
        onSelectAction(provider, action);
      },
      child: Text(label),
    );
  }
}
