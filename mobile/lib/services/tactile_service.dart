import 'package:flutter/services.dart';

/// Feedback modes triggered on interactive controls for elderly users.
enum TactileFeedbackKind { tap, confirm, warning }

/// Provides gentle physical vibration and system audio click feedback
/// to reassure elderly users—especially those with hand tremor or low vision.
class TactileService {
  TactileService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  int feedbackCount = 0;
  TactileFeedbackKind? lastKind;

  /// Plays tactile and subtle audio feedback when enabled by [isEnabled].
  Future<void> trigger({
    required bool isEnabled,
    TactileFeedbackKind kind = TactileFeedbackKind.tap,
  }) async {
    if (!isEnabled) return;
    feedbackCount += 1;
    lastKind = kind;
    if (!enabledPlatformCalls) return;

    try {
      switch (kind) {
        case TactileFeedbackKind.tap:
          await HapticFeedback.selectionClick();
        case TactileFeedbackKind.confirm:
          await HapticFeedback.mediumImpact();
        case TactileFeedbackKind.warning:
          await HapticFeedback.heavyImpact();
      }
      await SystemSound.play(SystemSoundType.click);
    } on MissingPluginException {
      // Ignore cleanly on headless widget tests or unsupported emulators.
    } on PlatformException {
      // Ignore cleanly if platform vibrator service is unavailable.
    }
  }
}
