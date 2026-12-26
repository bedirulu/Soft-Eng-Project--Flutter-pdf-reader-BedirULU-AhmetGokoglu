import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/reading_stats.dart';

/// Bottom status bar displaying active reading time, gamified tokens,
/// visual worm-book track, and page progress.
class ReadingStatusBar extends StatelessWidget {
  const ReadingStatusBar({
    super.key,
    required this.stats,
    required this.l10n,
  });

  final ReadingStats stats;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final String totalLabel =
        stats.totalPages == 0 ? '?' : '${stats.totalPages}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: colors.surfaceContainerHighest,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.t('readingTime', <String, String>{
                    'time': Formatters.formatDuration(stats.readingSeconds),
                  }),
                  style: TextStyle(color: colors.onSurface),
                ),
              ),
              Text(
                '🥈 ${stats.silverTokens}',
                style: TextStyle(color: colors.onSurface),
              ),
              const SizedBox(width: 12),
              Text(
                '🥇 ${stats.goldTokens}',
                style: TextStyle(color: colors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  Formatters.buildWormBookTrack(
                    stats.activePage,
                    stats.totalPages,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.t('pageCounter', <String, String>{
                  'current': '${stats.activePage}',
                  'total': totalLabel,
                }),
                style: TextStyle(color: colors.onSurface),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
