import 'package:flutter/material.dart';

import '../../application/reader_controller.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';

/// Settings bottom sheet controlling language, theme, inactivity timeout,
/// auto-scroll interval, and project information.
class SettingsSheet extends StatelessWidget {
  const SettingsSheet({
    super.key,
    required this.controller,
    required this.onOpenRepo,
  });

  final ReaderController controller;
  final VoidCallback onOpenRepo;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        final AppLocalizations l10n = controller.l10n;
        final int inactivityMinutes = controller.settings.inactivityMinutes;
        final int autoScrollSeconds = controller.settings.autoScrollSeconds;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.t('settings'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: controller.settings.languageCode,
                  decoration: InputDecoration(labelText: l10n.t('language')),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
                    DropdownMenuItem(value: 'en', child: Text('English')),
                    DropdownMenuItem(value: 'es', child: Text('Español')),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      controller.setLanguage(value);
                    }
                  },
                ),
                const SizedBox(height: 6),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.t('darkMode')),
                  value: controller.settings.isDarkMode,
                  onChanged: (_) => controller.toggleTheme(),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.t('inactivityStart')),
                  subtitle: Slider(
                    value: inactivityMinutes.toDouble(),
                    min: AppConstants.minInactivityMinutes.toDouble(),
                    max: AppConstants.maxInactivityMinutes.toDouble(),
                    divisions:
                        AppConstants.maxInactivityMinutes -
                        AppConstants.minInactivityMinutes,
                    label: l10n.t('minutesShort', <String, String>{
                      'value': '$inactivityMinutes',
                    }),
                    onChanged: (double value) {
                      controller.setInactivityMinutes(value.round());
                    },
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.t('autoScrollInterval')),
                  subtitle: Slider(
                    value: autoScrollSeconds.toDouble(),
                    min: AppConstants.minAutoScrollSeconds.toDouble(),
                    max: AppConstants.maxAutoScrollSeconds.toDouble(),
                    divisions:
                        AppConstants.maxAutoScrollSeconds -
                        AppConstants.minAutoScrollSeconds,
                    label: l10n.t('secondsShort', <String, String>{
                      'value': '$autoScrollSeconds',
                    }),
                    onChanged: (double value) {
                      controller.setAutoScrollSeconds(value.round());
                    },
                  ),
                ),
                const SizedBox(height: 6),
                FilledButton.tonalIcon(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (BuildContext dialogContext) {
                        return AlertDialog(
                          title: Text(
                            l10n.t('aboutDialogTitle', <String, String>{
                              'version': AppConstants.appVersion,
                            }),
                          ),
                          content: Text(l10n.t('aboutDialogBody')),
                          actions: <Widget>[
                            TextButton(
                              onPressed: () {
                                Navigator.pop(dialogContext);
                                onOpenRepo();
                              },
                              child: Text(l10n.t('openRepo')),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(l10n.t('close')),
                            ),
                          ],
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.support_agent),
                  label: Text(l10n.t('feedback')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
