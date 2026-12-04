import { useCallback, useEffect, useState } from 'react';
import type {
  AccessibilityPreset,
  AuthMode,
  ElderPrefs,
  TextScale,
  VoicePrompt,
} from '../schemas/jknSchemas.ts';
import { playVoicePrompt, stopSpeaking } from '../services/speechService.ts';
import { loadElderPrefs, saveElderPrefs } from '../services/storageService.ts';
import { triggerTactileCue, type TactileCueKind } from '../services/tactileFeedback.ts';

export interface ElderPrefsController {
  prefs: ElderPrefs;
  isEkstra: boolean;
  isJumbo: boolean;
  toggleTextScale: () => void;
  setTextScale: (scale: TextScale) => void;
  applyPreset: (preset: AccessibilityPreset) => void;
  toggleWarmAntiGlare: () => void;
  toggleHighContrastBorders: () => void;
  toggleLargeTouchSpacing: () => void;
  toggleReduceMotion: () => void;
  toggleAutoVoice: () => void;
  toggleTactileFeedback: () => void;
  playCue: (kind?: TactileCueKind) => void;
  speakNow: (prompt: VoicePrompt, isCustomAccount?: boolean) => boolean;
  loginWithMode: (mode: AuthMode) => void;
  logoutToAuthScreen: () => void;
}

const PRESET_CONFIGS: Record<
  AccessibilityPreset,
  Pick<
    ElderPrefs,
    | 'textScale'
    | 'warmAntiGlare'
    | 'highContrastBorders'
    | 'largeTouchSpacing'
    | 'reduceMotion'
  >
> = {
  standar: {
    textScale: 'besar',
    warmAntiGlare: false,
    highContrastBorders: false,
    largeTouchSpacing: false,
    reduceMotion: false,
  },
  buram: {
    textScale: 'jumbo',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: false,
  },
  silau: {
    textScale: 'ekstra',
    warmAntiGlare: true,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: true,
  },
  kontras: {
    textScale: 'ekstra',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: false,
  },
  tremor: {
    textScale: 'ekstra',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: true,
    reduceMotion: true,
  },
};

export function useElderPrefs(): ElderPrefsController {
  const [prefs, setPrefs] = useState<ElderPrefs>(() => loadElderPrefs());

  useEffect(() => {
    saveElderPrefs(prefs);
  }, [prefs]);

  useEffect(() => {
    return () => {
      stopSpeaking();
    };
  }, []);

  const playCue = useCallback(
    (kind: TactileCueKind = 'tap') => {
      triggerTactileCue(kind, prefs.tactileFeedback);
    },
    [prefs.tactileFeedback],
  );

  const toggleTextScale = useCallback(() => {
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({
      ...prev,
      textScale:
        prev.textScale === 'besar'
          ? 'ekstra'
          : prev.textScale === 'ekstra'
            ? 'jumbo'
            : 'besar',
    }));
  }, [prefs.tactileFeedback]);

  const setTextScale = useCallback(
    (scale: TextScale) => {
      triggerTactileCue('tap', prefs.tactileFeedback);
      setPrefs((prev) => ({ ...prev, textScale: scale }));
    },
    [prefs.tactileFeedback],
  );

  const applyPreset = useCallback(
    (preset: AccessibilityPreset) => {
      triggerTactileCue('confirm', prefs.tactileFeedback);
      const next = PRESET_CONFIGS[preset];
      setPrefs((prev) => ({
        ...prev,
        activePreset: preset,
        ...next,
      }));
    },
    [prefs.tactileFeedback],
  );

  const toggleWarmAntiGlare = useCallback(() => {
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, warmAntiGlare: !prev.warmAntiGlare }));
  }, [prefs.tactileFeedback]);

  const toggleHighContrastBorders = useCallback(() => {
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, highContrastBorders: !prev.highContrastBorders }));
  }, [prefs.tactileFeedback]);

  const toggleLargeTouchSpacing = useCallback(() => {
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, largeTouchSpacing: !prev.largeTouchSpacing }));
  }, [prefs.tactileFeedback]);

  const toggleReduceMotion = useCallback(() => {
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, reduceMotion: !prev.reduceMotion }));
  }, [prefs.tactileFeedback]);

  const toggleAutoVoice = useCallback(() => {
    const nextVoice = !prefs.autoVoice;
    triggerTactileCue('confirm', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, autoVoice: nextVoice }));
    if (nextVoice) {
      playVoicePrompt({
        clipId: 'voice-enabled',
        text: 'Panduan suara diaktifkan.',
      });
    } else {
      stopSpeaking();
    }
  }, [prefs.autoVoice, prefs.tactileFeedback]);

  const toggleTactileFeedback = useCallback(() => {
    const nextTactile = !prefs.tactileFeedback;
    setPrefs((prev) => ({ ...prev, tactileFeedback: nextTactile }));
    if (nextTactile) {
      triggerTactileCue('confirm', true);
    }
  }, [prefs.tactileFeedback]);

  const speakNow = useCallback(
    (prompt: VoicePrompt, isCustomAccount = false): boolean => {
      const res = playVoicePrompt({
        ...prompt,
        forceDynamicTts: prompt.forceDynamicTts ?? isCustomAccount,
      });
      return res.supported;
    },
    [],
  );

  const loginWithMode = useCallback(
    (mode: AuthMode) => {
      triggerTactileCue('confirm', prefs.tactileFeedback);
      setPrefs((prev) => ({
        ...prev,
        isAuthenticated: true,
        lastAuthMode: mode,
      }));
    },
    [prefs.tactileFeedback],
  );

  const logoutToAuthScreen = useCallback(() => {
    stopSpeaking();
    triggerTactileCue('tap', prefs.tactileFeedback);
    setPrefs((prev) => ({ ...prev, isAuthenticated: false }));
  }, [prefs.tactileFeedback]);

  return {
    prefs,
    isEkstra: prefs.textScale === 'ekstra' || prefs.textScale === 'jumbo',
    isJumbo: prefs.textScale === 'jumbo',
    toggleTextScale,
    setTextScale,
    applyPreset,
    toggleWarmAntiGlare,
    toggleHighContrastBorders,
    toggleLargeTouchSpacing,
    toggleReduceMotion,
    toggleAutoVoice,
    toggleTactileFeedback,
    playCue,
    speakNow,
    loginWithMode,
    logoutToAuthScreen,
  };
}
