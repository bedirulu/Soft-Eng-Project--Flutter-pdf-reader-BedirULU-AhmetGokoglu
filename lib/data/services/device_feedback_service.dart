import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Abstraction over hardware feedback mechanisms (wakelock, haptic/vibration,
/// and accelerometer movement) so desktop/web platforms and tests degrade safely.
abstract interface class DeviceFeedbackService {
  Future<void> enableWakelock();
  Future<void> disableWakelock();
  Future<void> triggerInactivityVibration();
  Future<void> triggerEmojiTransitionVibration({required bool intense});
  Stream<double> motionMagnitudeStream();
}

/// Platform-safe implementation wrapping `wakelock_plus`, `vibration`, and
/// `sensors_plus` with graceful no-op fallbacks on unsupported targets.
class PlatformDeviceFeedbackService implements DeviceFeedbackService {
  bool get _supportsMobileHardware =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> enableWakelock() async {
    try {
      await WakelockPlus.enable();
    } catch (_) {}
  }

  @override
  Future<void> disableWakelock() async {
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }

  @override
  Future<void> triggerInactivityVibration() async {
    if (!_supportsMobileHardware) {
      return;
    }
    try {
      await HapticFeedback.heavyImpact();
      await HapticFeedback.vibrate();
      await Future<void>.delayed(const Duration(milliseconds: 140));
      await HapticFeedback.heavyImpact();
    } catch (_) {}

    await _vibratePattern(
      pattern: const <int>[0, 110, 90, 140],
      intensities: const <int>[0, 200, 0, 255],
    );
  }

  @override
  Future<void> triggerEmojiTransitionVibration({required bool intense}) async {
    if (!_supportsMobileHardware) {
      return;
    }
    try {
      await HapticFeedback.heavyImpact();
      if (intense) {
        await HapticFeedback.vibrate();
      }
    } catch (_) {}

    await _vibratePattern(
      pattern: intense ? const <int>[0, 120, 60, 140] : const <int>[0, 100],
      intensities:
          intense ? const <int>[0, 255, 0, 255] : const <int>[0, 220],
    );
  }

  Future<void> _vibratePattern({
    required List<int> pattern,
    required List<int> intensities,
  }) async {
    try {
      final bool hasVibrator = await Vibration.hasVibrator();
      if (!hasVibrator) {
        return;
      }
      final bool hasAmplitude = await Vibration.hasAmplitudeControl();
      if (hasAmplitude) {
        await Vibration.vibrate(pattern: pattern, intensities: intensities);
      } else {
        await Vibration.vibrate(pattern: pattern);
      }
    } catch (_) {}
  }

  @override
  Stream<double> motionMagnitudeStream() {
    if (!_supportsMobileHardware) {
      return const Stream<double>.empty();
    }
    try {
      return accelerometerEventStream()
          .map(
            (AccelerometerEvent event) =>
                event.x.abs() + event.y.abs() + event.z.abs(),
          )
          .handleError((Object _) {});
    } catch (_) {
      return const Stream<double>.empty();
    }
  }
}

/// Test double performing no platform calls.
class NoOpDeviceFeedbackService implements DeviceFeedbackService {
  NoOpDeviceFeedbackService({Stream<double>? motionStream})
      : _motionStream = motionStream ?? const Stream<double>.empty();

  final Stream<double> _motionStream;
  bool wakelockEnabled = false;
  int inactivityVibrations = 0;
  int emojiTransitionVibrations = 0;

  @override
  Future<void> enableWakelock() async {
    wakelockEnabled = true;
  }

  @override
  Future<void> disableWakelock() async {
    wakelockEnabled = false;
  }

  @override
  Future<void> triggerInactivityVibration() async {
    inactivityVibrations++;
  }

  @override
  Future<void> triggerEmojiTransitionVibration({required bool intense}) async {
    emojiTransitionVibrations++;
  }

  @override
  Stream<double> motionMagnitudeStream() => _motionStream;
}
