import { useCallback, useEffect, useState } from 'react';
import type {
  AccessibilityPreset,
  AuthMode,
  ElderPrefs,
  HapticStrength,
  TextScale,
  VoicePrompt,
} from '../schemas/jknSchemas.ts';
import {
  isSpeakingNow,
  playVoicePrompt,
  playVoicePromptAfterDelay,
  stopSpeaking,
  subscribeSpeakingState,
} from '../services/speechService.ts';
import { loadElderPrefs, saveElderPrefs } from '../services/storageService.ts';
import { triggerTactileCue, type TactileCueKind } from '../services/tactileFeedback.ts';

export interface ElderPrefsController {
  prefs: ElderPrefs;
  isEkstra: boolean;
  isJumbo: boolean;
  isSpeaking: boolean;
  toggleTextScale: () => void;
  setTextScale: (scale: TextScale) => void;
  applyPreset: (preset: AccessibilityPreset) => void;
  toggleWarmAntiGlare: () => void;
  toggleHighContrastBorders: () => void;
  toggleLargeTouchSpacing: () => void;
  toggleReduceMotion: () => void;
  toggleAutoVoice: () => void;
  toggleTactileFeedback: () => void;
  setHapticStrength: (strength: HapticStrength) => void;
  playCue: (kind?: TactileCueKind) => void;
  speakNow: (prompt: VoicePrompt, isCustomAccount?: boolean) => boolean;
  speakAfterDelay: (
    prompt: VoicePrompt,
    delayMs: number,
    isCustomAccount?: boolean,
  ) => void;
  stopVoice: () => void;
  testQueueCallSound: () => void;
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
    | 'autoVoice'
    | 'hapticStrength'
    | 'tactileFeedback'
  >
> = {
  standar: {
    textScale: 'besar',
    warmAntiGlare: false,
    highContrastBorders: false,
    largeTouchSpacing: false,
    reduceMotion: false,
    autoVoice: false,
    hapticStrength: 'lembut',
    tactileFeedback: true,
  },
  buram: {
    textScale: 'jumbo',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: false,
    autoVoice: true,
    hapticStrength: 'lembut',
    tactileFeedback: true,
  },
  silau: {
    textScale: 'ekstra',
    warmAntiGlare: true,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: true,
    autoVoice: false,
    hapticStrength: 'lembut',
    tactileFeedback: true,
  },
  kontras: {
    textScale: 'ekstra',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: false,
    reduceMotion: false,
    autoVoice: false,
    hapticStrength: 'lembut',
    tactileFeedback: true,
  },
  tremor: {
    textScale: 'ekstra',
    warmAntiGlare: false,
    highContrastBorders: true,
    largeTouchSpacing: true,
    reduceMotion: true,
    autoVoice: false,
    hapticStrength: 'kuat',
    tactileFeedback: true,
  },
};

export function useElderPrefs(): ElderPrefsController {
  const [prefs, setPrefs] = useState<ElderPrefs>(() => loadElderPrefs());
  const [isSpeaking, setIsSpeaking] = useState<boolean>(() => isSpeakingNow());

  useEffect(() => {
    saveElderPrefs(prefs);
  }, [prefs]);

  useEffect(() => {
    const unsubscribe = subscribeSpeakingState(setIsSpeaking);
    return () => {
      unsubscribe();
      stopSpeaking();
    };
  }, []);

  const playCue = useCallback(
    (kind: TactileCueKind = 'tap') => {
      triggerTactileCue(kind, prefs.tactileFeedback, prefs.hapticStrength);
    },
    [prefs.hapticStrength, prefs.tactileFeedback],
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
      const next = PRESET_CONFIGS[preset];
      triggerTactileCue('confirm', next.tactileFeedback, next.hapticStrength);
      setPrefs((prev) => ({
        ...prev,
        activePreset: preset,
        ...next,
      }));
    },
    [],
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
    setPrefs((prev) => ({
      ...prev,
      autoVoice: nextVoice,
    }));
    if (nextVoice) {
      playVoicePrompt({
        forceDynamicTts: true,
        text: 'Panduan suara otomatis diaktifkan.',
      });
    } else {
      stopSpeaking();
    }
  }, [prefs.autoVoice, prefs.tactileFeedback]);

  const toggleTactileFeedback = useCallback(() => {
    const nextTactile = !prefs.tactileFeedback;
    const nextStrength: HapticStrength = nextTactile
      ? prefs.hapticStrength === 'mati'
        ? 'lembut'
        : prefs.hapticStrength
      : 'mati';
    setPrefs((prev) => ({
      ...prev,
      tactileFeedback: nextTactile,
      hapticStrength: nextStrength,
    }));
    if (nextTactile) {
      triggerTactileCue('confirm', true, nextStrength);
    }
  }, [prefs.hapticStrength, prefs.tactileFeedback]);

  const setHapticStrength = useCallback((strength: HapticStrength) => {
    const enabled = strength !== 'mati';
    setPrefs((prev) => ({
      ...prev,
      hapticStrength: strength,
      tactileFeedback: enabled,
    }));
    if (enabled) {
      triggerTactileCue('confirm', true, strength);
    }
  }, []);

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

  const speakAfterDelay = useCallback(
    (prompt: VoicePrompt, delayMs: number, isCustomAccount = false): void => {
      playVoicePromptAfterDelay(
        {
          ...prompt,
          forceDynamicTts: prompt.forceDynamicTts ?? isCustomAccount,
        },
        delayMs,
      );
    },
    [],
  );

  const stopVoice = useCallback(() => {
    stopSpeaking();
  }, []);

  const testQueueCallSound = useCallback(() => {
    triggerTactileCue('queueCall', true);
    playVoicePromptAfterDelay(
      {
        forceDynamicTts: true,
        text: 'Contoh bel panggilan antrean. Nomor antrean P-009, silakan menuju ruang periksa Poli Umum.',
      },
      850,
    );
  }, []);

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
    isSpeaking,
    toggleTextScale,
    setTextScale,
    applyPreset,
    toggleWarmAntiGlare,
    toggleHighContrastBorders,
    toggleLargeTouchSpacing,
    toggleReduceMotion,
    toggleAutoVoice,
    toggleTactileFeedback,
    setHapticStrength,
    playCue,
    speakNow,
    speakAfterDelay,
    stopVoice,
    testQueueCallSound,
    loginWithMode,
    logoutToAuthScreen,
  };
}
