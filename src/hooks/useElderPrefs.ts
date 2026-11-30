import { useCallback, useEffect, useState } from 'react';
import type { AuthMode, ElderPrefs, TextScale, VoicePrompt } from '../schemas/jknSchemas.ts';
import { playVoicePrompt, stopSpeaking } from '../services/speechService.ts';
import { loadElderPrefs, saveElderPrefs } from '../services/storageService.ts';

export interface ElderPrefsController {
  prefs: ElderPrefs;
  isEkstra: boolean;
  toggleTextScale: () => void;
  setTextScale: (scale: TextScale) => void;
  toggleAutoVoice: () => void;
  speakNow: (prompt: VoicePrompt) => boolean;
  loginWithMode: (mode: AuthMode) => void;
  logoutToAuthScreen: () => void;
}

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

  const toggleTextScale = useCallback(() => {
    setPrefs((prev) => ({
      ...prev,
      textScale: prev.textScale === 'besar' ? 'ekstra' : 'besar',
    }));
  }, []);

  const setTextScale = useCallback((scale: TextScale) => {
    setPrefs((prev) => ({ ...prev, textScale: scale }));
  }, []);

  const toggleAutoVoice = useCallback(() => {
    const nextVoice = !prefs.autoVoice;
    setPrefs((prev) => ({ ...prev, autoVoice: nextVoice }));
    if (nextVoice) {
      playVoicePrompt({
        clipId: 'voice-enabled',
        text: 'Panduan suara diaktifkan.',
      });
    } else {
      stopSpeaking();
    }
  }, [prefs.autoVoice]);

  const speakNow = useCallback((prompt: VoicePrompt): boolean => {
    const res = playVoicePrompt(prompt);
    return res.supported;
  }, []);

  const loginWithMode = useCallback((mode: AuthMode) => {
    setPrefs((prev) => ({
      ...prev,
      isAuthenticated: true,
      lastAuthMode: mode,
    }));
  }, []);

  const logoutToAuthScreen = useCallback(() => {
    stopSpeaking();
    setPrefs((prev) => ({ ...prev, isAuthenticated: false }));
  }, []);

  return {
    prefs,
    isEkstra: prefs.textScale === 'ekstra',
    toggleTextScale,
    setTextScale,
    toggleAutoVoice,
    speakNow,
    loginWithMode,
    logoutToAuthScreen,
  };
}
