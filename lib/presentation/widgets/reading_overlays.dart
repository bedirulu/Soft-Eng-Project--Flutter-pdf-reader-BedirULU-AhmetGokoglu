import 'package:flutter/material.dart';

/// Full-screen non-blocking overlay showing an animated emoji progression when
/// the user remains inactive beyond the configured timeout.
class IdleEmojiOverlay extends StatelessWidget {
  const IdleEmojiOverlay({
    super.key,
    required this.emoji,
    required this.seconds,
  });

  final String emoji;
  final int seconds;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withValues(alpha: 0.92),
          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.82, end: 1).animate(animation),
                  child: child,
                ),
              );
            },
            child: Builder(
              key: ValueKey<String>('$emoji-$seconds'),
              builder: (BuildContext context) {
                final double size =
                    MediaQuery.of(context).size.shortestSide * 0.48;
                return Text(
                  emoji,
                  style: TextStyle(fontSize: size, height: 1),
                  textAlign: TextAlign.center,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Brief translucent flash triggered when the user scrolls pages too rapidly.
class FlashOverlay extends StatelessWidget {
  const FlashOverlay({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: visible ? 0.75 : 0,
          duration: const Duration(milliseconds: 100),
          child: Container(color: Colors.white),
        ),
      ),
    );
  }
}
