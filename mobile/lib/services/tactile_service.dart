import 'package:flutter/services.dart';

import '../models/jkn_models.dart';

/// Feedback modes triggered on interactive controls and clinical events for elderly users.
enum TactileFeedbackKind { tap, confirm, warning, queueCall, referralReady }

/// Provides calibrated haptic vibration (`Mati`/`Lembut`/`Kuat`) and warm chime
/// feedback tailored for elderly users with reduced tactile sensitivity or tremor.
class TactileService {
  TactileService({this.enabledPlatformCalls = true});

  static const MethodChannel _soundChannel = MethodChannel(
    'com.imkjkn.mobile_jkn_lansia/elder_sound',
  );

  final bool enabledPlatformCalls;
  int feedbackCount = 0;
  TactileFeedbackKind? lastKind;
  HapticStrength? lastStrength;

  /// Plays tactile and semantic chime feedback respecting [isEnabled] and [strength].
  Future<void> trigger({
    required bool isEnabled,
    TactileFeedbackKind kind = TactileFeedbackKind.tap,
    HapticStrength strength = HapticStrength.lembut,
  }) async {
    final bool isClinicalAlert = kind == TactileFeedbackKind.queueCall ||
        kind == TactileFeedbackKind.referralReady;
    final bool shouldPlaySound = isEnabled || isClinicalAlert;
    final HapticStrength effectiveStrength =
        isEnabled ? strength : HapticStrength.mati;

    if (!shouldPlaySound && effectiveStrength == HapticStrength.mati) return;
    feedbackCount += 1;
    lastKind = kind;
    lastStrength = effectiveStrength;
    if (!enabledPlatformCalls) return;

    try {
      try {
        await _soundChannel.invokeMethod<void>(
          'playCue',
          <String, dynamic>{
            'kind': kind.name,
            'strength': effectiveStrength.name,
            'playSound': shouldPlaySound,
          },
        );
      } on MissingPluginException {
        if (effectiveStrength != HapticStrength.mati) {
          switch (kind) {
            case TactileFeedbackKind.tap:
              await HapticFeedback.selectionClick();
            case TactileFeedbackKind.confirm:
              await HapticFeedback.mediumImpact();
            case TactileFeedbackKind.warning:
              await HapticFeedback.heavyImpact();
            case TactileFeedbackKind.queueCall:
              await HapticFeedback.heavyImpact();
            case TactileFeedbackKind.referralReady:
              await HapticFeedback.mediumImpact();
          }
        }
        if (shouldPlaySound) {
          await SystemSound.play(SystemSoundType.click);
        }
      }
    } on MissingPluginException {
      // Ignore cleanly on headless widget tests or unsupported emulators.
    } on PlatformException {
      // Ignore cleanly if platform vibrator service is unavailable.
    }
  }
}
