import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';

/// Rapid Serial Visual Presentation (RSVP) speed reading screen displaying
/// document words sequentially at a configurable WPM rate.
class SpeedReaderScreen extends StatefulWidget {
  const SpeedReaderScreen({
    super.key,
    required this.text,
    required this.l10n,
  });

  final String text;
  final AppLocalizations l10n;

  @override
  State<SpeedReaderScreen> createState() => _SpeedReaderScreenState();
}

class _SpeedReaderScreenState extends State<SpeedReaderScreen> {
  late final List<String> _words;

  Timer? _timer;
  int _index = 0;
  double _wpm = AppConstants.defaultSpeedReaderWpm;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _words = widget.text
        .split(RegExp(r'\s+'))
        .map((String word) => word.trim())
        .where((String word) => word.isNotEmpty)
        .toList();
    _startStream();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Duration _stepDuration() {
    final int ms = (60000 / _wpm).round().clamp(60, 1200);
    return Duration(milliseconds: ms);
  }

  void _startStream() {
    _timer?.cancel();
    if (!_isPlaying || _words.isEmpty) {
      return;
    }

    _timer = Timer.periodic(_stepDuration(), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_index < _words.length - 1) {
          _index++;
        } else {
          _isPlaying = false;
          timer.cancel();
        }
      });
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
    _startStream();
  }

  void _restart() {
    setState(() {
      _index = 0;
      _isPlaying = true;
    });
    _startStream();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = widget.l10n;
    final int total = _words.length;
    final String activeWord =
        total == 0 ? l10n.t('noText') : _words[_index.clamp(0, total - 1)];

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(l10n.t('speedReaderTitle')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: <Widget>[
              LinearProgressIndicator(
                value: total == 0 ? 0 : (_index + 1) / total,
                backgroundColor: Colors.white24,
                color: Colors.cyanAccent,
                minHeight: 8,
              ),
              const SizedBox(height: 16),
              Text(
                l10n.t('wordProgress', <String, String>{
                  'current': '${total == 0 ? 0 : _index + 1}',
                  'total': '$total',
                }),
                style: const TextStyle(color: Colors.white70),
              ),
              const Spacer(),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                transitionBuilder:
                    (Widget child, Animation<double> animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: Container(
                  key: ValueKey<String>('$activeWord-$_index'),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade300,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    activeWord,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                      fontSize: 38,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.t('speedReaderHint'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const Spacer(),
              Row(
                children: <Widget>[
                  Text(
                    l10n.t('speedLabel'),
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Slider(
                      value: _wpm,
                      min: AppConstants.minSpeedReaderWpm,
                      max: AppConstants.maxSpeedReaderWpm,
                      divisions: 60,
                      label: '${_wpm.round()} WPM',
                      onChanged: (double value) {
                        setState(() {
                          _wpm = value;
                        });
                        _startStream();
                      },
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  FilledButton.tonalIcon(
                    onPressed: _restart,
                    icon: const Icon(Icons.replay),
                    label: Text(l10n.t('rewind')),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: total == 0 ? null : _togglePlayPause,
                    icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    label: Text(
                      _isPlaying ? l10n.t('pause') : l10n.t('play'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
