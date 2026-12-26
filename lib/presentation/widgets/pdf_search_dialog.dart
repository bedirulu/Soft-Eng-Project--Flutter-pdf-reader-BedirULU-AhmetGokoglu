import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';

/// Modal dialog allowing in-document text search and match navigation.
class PdfSearchDialog extends StatelessWidget {
  const PdfSearchDialog({
    super.key,
    required this.controller,
    required this.l10n,
    required this.onSearch,
    required this.onPrevious,
    required this.onNext,
    required this.onClear,
  });

  final TextEditingController controller;
  final AppLocalizations l10n;
  final VoidCallback onSearch;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(l10n.t('searchTitle')),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(hintText: l10n.t('searchHint')),
        onSubmitted: (_) {
          onSearch();
          Navigator.pop(context);
        },
      ),
      actions: <Widget>[
        TextButton(onPressed: onPrevious, child: Text(l10n.t('searchPrev'))),
        TextButton(onPressed: onNext, child: Text(l10n.t('searchNext'))),
        TextButton(onPressed: onClear, child: Text(l10n.t('searchClear'))),
        FilledButton(
          onPressed: () {
            onSearch();
            Navigator.pop(context);
          },
          child: Text(l10n.t('searchBtn')),
        ),
      ],
    );
  }
}
