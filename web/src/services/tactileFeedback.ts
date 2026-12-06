import type { HapticStrength } from '../schemas/jknSchemas.ts';

export type TactileCueKind =
  | 'tap'
  | 'confirm'
  | 'alert'
  | 'queueCall'
  | 'referralReady';

interface ToneSpec {
  freqHz: number;
  delaySec: number;
  durationSec: number;
  gain: number;
}

const CUE_PATTERNS: Record<TactileCueKind, readonly ToneSpec[]> = {
  tap: [{ freqHz: 420, delaySec: 0, durationSec: 0.05, gain: 0.032 }],
  confirm: [
    { freqHz: 523.25, delaySec: 0, durationSec: 0.14, gain: 0.05 },
    { freqHz: 659.25, delaySec: 0.095, durationSec: 0.2, gain: 0.055 },
  ],
  alert: [
    { freqHz: 329.63, delaySec: 0, durationSec: 0.15, gain: 0.05 },
    { freqHz: 261.63, delaySec: 0.13, durationSec: 0.22, gain: 0.05 },
  ],
  queueCall: [
    { freqHz: 392.0, delaySec: 0, durationSec: 0.34, gain: 0.075 },
    { freqHz: 493.88, delaySec: 0.22, durationSec: 0.36, gain: 0.075 },
    { freqHz: 587.33, delaySec: 0.44, durationSec: 0.48, gain: 0.08 },
  ],
  referralReady: [
    { freqHz: 523.25, delaySec: 0, durationSec: 0.24, gain: 0.055 },
    { freqHz: 659.25, delaySec: 0.14, durationSec: 0.26, gain: 0.055 },
    { freqHz: 783.99, delaySec: 0.28, durationSec: 0.36, gain: 0.06 },
  ],
};

let sharedAudioCtx: AudioContext | null = null;

function getSharedAudioContext(): AudioContext | null {
  if (typeof window === 'undefined' || typeof window.AudioContext === 'undefined') {
    return null;
  }
  if (!sharedAudioCtx || sharedAudioCtx.state === 'closed') {
    sharedAudioCtx = new window.AudioContext();
  }
  if (sharedAudioCtx.state === 'suspended') {
    void sharedAudioCtx.resume().catch(() => undefined);
  }
  return sharedAudioCtx;
}

/**
 * Provides calibrated low-frequency chimes (330-880 Hz, safe for presbycusis)
 * and vibration patterns respecting the selected elderly haptic strength.
 */
export function triggerTactileCue(
  kind: TactileCueKind,
  enabled: boolean,
  strength: HapticStrength = 'lembut',
): void {
  if (typeof window === 'undefined') {
    return;
  }

  const isClinicalAlert = kind === 'queueCall' || kind === 'referralReady';
  const effectiveStrength: HapticStrength = enabled ? strength : 'mati';
  const shouldPlaySound = enabled || isClinicalAlert;
  if (!shouldPlaySound && effectiveStrength === 'mati') {
    return;
  }

  try {
    if (
      effectiveStrength !== 'mati' &&
      typeof navigator !== 'undefined' &&
      typeof navigator.vibrate === 'function'
    ) {
      const strong = effectiveStrength === 'kuat';
      const pattern =
        kind === 'queueCall'
          ? strong
            ? [110, 95, 110, 95, 180]
            : [65, 85, 65, 85, 110]
          : kind === 'referralReady'
            ? strong
              ? [60, 70, 85]
              : [30, 50, 40]
            : kind === 'confirm'
              ? strong
                ? [55, 65, 65]
                : [22, 40, 25]
              : kind === 'alert'
                ? strong
                  ? [75, 70, 75]
                  : [35, 50, 35]
                : strong
                  ? 40
                  : 16;
      navigator.vibrate(pattern);
    }
  } catch {
    // Ignore vibration errors on unsupported desktop browsers.
  }

  if (!shouldPlaySound) return;
  const ctx = getSharedAudioContext();
  if (!ctx) return;

  try {
    const notes = CUE_PATTERNS[kind];
    const gainScale = effectiveStrength === 'kuat' ? 1.25 : 1.0;
    const baseTime = ctx.currentTime;

    for (const note of notes) {
      const start = baseTime + note.delaySec;
      const stop = start + note.durationSec;

      const osc = ctx.createOscillator();
      const overtone = ctx.createOscillator();
      const gain = ctx.createGain();
      const overtoneGain = ctx.createGain();

      osc.type = 'sine';
      osc.frequency.setValueAtTime(note.freqHz, start);

      overtone.type = 'sine';
      overtone.frequency.setValueAtTime(note.freqHz * 2, start);
      overtoneGain.gain.setValueAtTime(0.18, start);

      gain.gain.setValueAtTime(0.0001, start);
      gain.gain.linearRampToValueAtTime(note.gain * gainScale, start + 0.01);
      gain.gain.exponentialRampToValueAtTime(0.0001, stop);

      osc.connect(gain);
      overtone.connect(overtoneGain);
      overtoneGain.connect(gain);
      gain.connect(ctx.destination);

      osc.start(start);
      overtone.start(start);
      osc.stop(stop + 0.01);
      overtone.stop(stop + 0.01);
    }
  } catch {
    // AudioContext may be blocked before user interaction or absent in test envs.
  }
}
