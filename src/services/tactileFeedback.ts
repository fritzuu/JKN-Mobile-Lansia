export type TactileCueKind = 'tap' | 'confirm' | 'alert';

/**
 * Provides gentle low-frequency audio (safe for presbycusis) and optional vibration
 * so elderly users feel clear tactile confirmation when touching glass screens.
 */
export function triggerTactileCue(kind: TactileCueKind, enabled: boolean): void {
  if (!enabled || typeof window === 'undefined') {
    return;
  }

  try {
    if (typeof navigator !== 'undefined' && typeof navigator.vibrate === 'function') {
      const pattern = kind === 'confirm' ? [22, 35, 22] : kind === 'alert' ? [40, 40, 40] : 16;
      navigator.vibrate(pattern);
    }
  } catch {
    // Ignore vibration errors on unsupported desktop browsers.
  }

  if (typeof window.AudioContext === 'undefined') {
    return;
  }

  try {
    const ctx = new window.AudioContext();
    const osc = ctx.createOscillator();
    const gain = ctx.createGain();
    const now = ctx.currentTime;

    osc.type = 'sine';
    const baseFreq = kind === 'confirm' ? 392 : kind === 'alert' ? 294 : 330;
    osc.frequency.setValueAtTime(baseFreq, now);
    if (kind === 'confirm') {
      osc.frequency.setValueAtTime(440, now + 0.06);
    }

    gain.gain.setValueAtTime(0.0001, now);
    gain.gain.linearRampToValueAtTime(0.045, now + 0.015);
    gain.gain.exponentialRampToValueAtTime(0.0001, now + 0.14);

    osc.connect(gain);
    gain.connect(ctx.destination);
    osc.start(now);
    osc.stop(now + 0.15);

    window.setTimeout(() => {
      void ctx.close().catch(() => undefined);
    }, 220);
  } catch {
    // AudioContext may be blocked before user interaction or absent in test envs.
  }
}
