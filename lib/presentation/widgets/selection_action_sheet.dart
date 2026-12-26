import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';

/// Bottom sheet displayed when text is selected inside the PDF viewer.
class SelectionActionSheet extends StatefulWidget {
  const SelectionActionSheet({
    super.key,
    required this.selectedText,
    required this.l10n,
    required this.onTranslate,
    required this.onSearch,
    required this.onTdk,
    required this.onAddNote,
    required this.onOpenAi,
    required this.onShare,
    required this.onHighlight,
    required this.onAddToVocabulary,
  });

  final String selectedText;
  final AppLocalizations l10n;
  final VoidCallback onTranslate;
  final VoidCallback onSearch;
  final VoidCallback onTdk;
  final VoidCallback onAddNote;
  final VoidCallback onOpenAi;
  final VoidCallback onShare;
  final void Function(String colorName, int colorValue) onHighlight;
  final VoidCallback onAddToVocabulary;

  @override
  State<SelectionActionSheet> createState() => _SelectionActionSheetState();
}

class _SelectionActionSheetState extends State<SelectionActionSheet> {
  bool _paletteOpen = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = widget.l10n;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              l10n.t('selectedLabel', <String, String>{
                'text': widget.selectedText,
              }),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            if (!_paletteOpen)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: <Widget>[
                  ElevatedButton.icon(
                    onPressed: widget.onTranslate,
                    icon: const Icon(Icons.translate, color: Colors.white),
                    label: Text(
                      l10n.t('translate'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onSearch,
                    icon: const Icon(Icons.search, color: Colors.white),
                    label: Text(
                      l10n.t('searchWord'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onTdk,
                    icon: const Icon(Icons.menu_book, color: Colors.white),
                    label: Text(
                      l10n.t('tdk'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _paletteOpen = true;
                      });
                    },
                    icon: const Icon(Icons.palette, color: Colors.black),
                    label: Text(
                      l10n.t('highlight'),
                      style: const TextStyle(color: Colors.black),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onAddNote();
                    },
                    icon: const Icon(Icons.note_add, color: Colors.white),
                    label: Text(
                      l10n.t('note'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepOrange,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onOpenAi();
                    },
                    icon: const Icon(Icons.smart_toy, color: Colors.white),
                    label: Text(
                      l10n.t('ai'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: widget.onShare,
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: Text(
                      l10n.t('share'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                    ),
                  ),
                ],
              )
            else
              Wrap(
                spacing: 10,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Text(
                    l10n.t('chooseColor'),
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  _colorOption(
                    context,
                    color: Colors.yellow,
                    label: l10n.t('colorYellow'),
                  ),
                  _colorOption(
                    context,
                    color: Colors.greenAccent,
                    label: l10n.t('colorGreen'),
                  ),
                  _colorOption(
                    context,
                    color: Colors.pinkAccent,
                    label: l10n.t('colorPink'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.onAddToVocabulary();
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.bookmark_add, color: Colors.white),
                    label: Text(
                      l10n.t('addToVocab'),
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueGrey,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _colorOption(
    BuildContext context, {
    required Color color,
    required String label,
  }) {
    return GestureDetector(
      onTap: () {
        widget.onHighlight(label, color.toARGB32());
        Navigator.pop(context);
      },
      child: CircleAvatar(backgroundColor: color, radius: 20),
    );
  }
}
