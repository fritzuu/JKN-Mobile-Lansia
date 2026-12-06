import type { VoiceClipId, VoicePrompt } from '../schemas/jknSchemas.ts';

export interface SpeechResult {
  supported: boolean;
  spoken: boolean;
  source: 'audio' | 'tts' | 'none';
}

let activeAudio: HTMLAudioElement | null = null;
let activeUtterance: SpeechSynthesisUtterance | null = null;
let delayedTimer: number | null = null;
let speakingState = false;
const speakingListeners = new Set<(speaking: boolean) => void>();

function notifySpeaking(next: boolean): void {
  if (speakingState === next) return;
  speakingState = next;
  for (const listener of speakingListeners) {
    listener(next);
  }
}

export function isSpeakingNow(): boolean {
  return speakingState;
}

export function subscribeSpeakingState(
  listener: (speaking: boolean) => void,
): () => void {
  speakingListeners.add(listener);
  return () => {
    speakingListeners.delete(listener);
  };
}

function formatSpokenClock(hourStr: string, minStr: string): string {
  const hour = Number.parseInt(hourStr, 10) || 0;
  const min = Number.parseInt(minStr, 10) || 0;
  if (min === 0) return String(hour);
  return `${String(hour)} lewat ${String(min)}`;
}

/**
 * Normalizes Indonesian JKN acronyms, queue numbers, and clock ranges so
 * browser and Android speech synthesis read them naturally.
 */
export function normalizeSpeechText(raw: string): string {
  let text = raw.trim();
  if (!text) return '';

  text = text.replace(/\b([A-Za-z])-0*(\d+)\b/g, (_, letter: string, num: string) => {
    return `${letter.toUpperCase()}, ${String(Number.parseInt(num, 10))}`;
  });

  text = text.replace(
    /(?:\bpukul\s+)?(\d{1,2}):(\d{2})\s*[-–]\s*(\d{1,2}):(\d{2})(?:\s*WIB)?\b/gi,
    (_, h1: string, m1: string, h2: string, m2: string) =>
      `pukul ${formatSpokenClock(h1, m1)} sampai ${formatSpokenClock(h2, m2)}`,
  );

  text = text.replace(
    /(?:\bpukul\s+)?(\d{1,2}):(\d{2})(?:\s*WIB)?\b/gi,
    (_, h: string, m: string) => `pukul ${formatSpokenClock(h, m)}`,
  );

  const replacements: readonly [RegExp, string][] = [
    [/\bs\/d\b/gi, 'sampai dengan'],
    [/\bdr\.(?=\s|$)/gi, 'dokter'],
    [/\bdr\b/gi, 'dokter'],
    [/\bSp\.PD\b/gi, 'spesialis penyakit dalam'],
    [/\bSp\.JP\b/gi, 'spesialis jantung'],
    [/\bSp\.N\b/gi, 'spesialis saraf'],
    [/\bSp\.M\b/gi, 'spesialis mata'],
    [/\bFKRTL\b/gi, 'Rumah Sakit'],
    [/\bFKTP\b/gi, 'Klinik'],
    [/\bRSUD\b/gi, 'Rumah Sakit Umum Daerah'],
    [/\bRS\b/gi, 'Rumah Sakit'],
    [/\bWIB\b/gi, 'waktu Indonesia barat'],
    [/\s*[•—–]\s*/g, ', '],
  ];

  for (const [pattern, replacement] of replacements) {
    text = text.replace(pattern, replacement);
  }

  return text.replace(/\s+/g, ' ').trim();
}

function stopFallbackTts(): void {
  activeUtterance = null;
  if (typeof window === 'undefined' || !('speechSynthesis' in window)) {
    return;
  }
  try {
    const synth = window.speechSynthesis;
    if (synth.speaking || synth.pending) {
      synth.cancel();
    }
  } catch {
    // Ignore cleanup errors when speech engine is unavailable.
  }
}

function speakFallbackTts(text: string): boolean {
  if (typeof window === 'undefined' || !('speechSynthesis' in window)) {
    notifySpeaking(false);
    return false;
  }
  try {
    const synth = window.speechSynthesis;
    if (synth.speaking || synth.pending) {
      synth.cancel();
    }
    const clean = normalizeSpeechText(text);
    if (!clean) {
      notifySpeaking(false);
      return false;
    }
    const normalized = /[.!?]$/.test(clean) ? clean : `${clean}.`;
    const utterance = new SpeechSynthesisUtterance(normalized);
    utterance.lang = 'id-ID';
    utterance.rate = 0.98;
    utterance.pitch = 1.0;

    const allVoices = typeof synth.getVoices === 'function' ? synth.getVoices() : [];
    const idVoices = allVoices.filter((v) => v.lang.toLowerCase().startsWith('id'));
    const preferredVoice =
      idVoices.find((v) => /google|natural|neural|online/i.test(v.name)) ??
      idVoices.find((v) => v.localService) ??
      idVoices[0];
    if (preferredVoice) {
      utterance.voice = preferredVoice;
    }

    utterance.onend = () => {
      if (activeUtterance === utterance) {
        activeUtterance = null;
        notifySpeaking(false);
      }
    };
    utterance.onerror = () => {
      if (activeUtterance === utterance) {
        activeUtterance = null;
        notifySpeaking(false);
      }
    };
    activeUtterance = utterance;
    notifySpeaking(true);
    synth.speak(utterance);
    return true;
  } catch {
    notifySpeaking(false);
    return false;
  }
}

export function stopSpeaking(): void {
  if (delayedTimer !== null && typeof window !== 'undefined') {
    window.clearTimeout(delayedTimer);
    delayedTimer = null;
  }
  if (activeAudio) {
    try {
      activeAudio.pause();
      activeAudio.currentTime = 0;
    } catch {
      // Ignore cleanup errors on unmounted media elements.
    }
    activeAudio = null;
  }
  stopFallbackTts();
  notifySpeaking(false);
}

/**
 * Hybrid voice engine: plays clean pre-rendered MP3 clips for default prompts and
 * switches to normalized dynamic speech synthesis for dynamic/custom flows.
 */
export function playVoicePrompt(prompt: VoicePrompt): SpeechResult {
  stopSpeaking();

  if (typeof window === 'undefined') {
    return { supported: false, spoken: false, source: 'none' };
  }

  if (!prompt.forceDynamicTts && prompt.clipId && typeof Audio !== 'undefined') {
    try {
      const audio = new Audio(`/audio/${prompt.clipId}.mp3`);
      audio.preload = 'auto';
      activeAudio = audio;
      notifySpeaking(true);
      audio.onended = () => {
        if (activeAudio === audio) {
          activeAudio = null;
          notifySpeaking(false);
        }
      };
      audio.onerror = () => {
        if (activeAudio === audio) {
          activeAudio = null;
        }
        speakFallbackTts(prompt.text);
      };

      void Promise.resolve(audio.play()).catch(() => {
        if (activeAudio === audio) {
          activeAudio = null;
        }
        speakFallbackTts(prompt.text);
      });
      return { supported: true, spoken: true, source: 'audio' };
    } catch {
      // Fall through to Web Speech fallback.
    }
  }

  const ttsOk = speakFallbackTts(prompt.text);
  return { supported: ttsOk, spoken: ttsOk, source: ttsOk ? 'tts' : 'none' };
}

export function playVoicePromptAfterDelay(
  prompt: VoicePrompt,
  delayMs: number,
): void {
  stopSpeaking();
  if (typeof window === 'undefined' || delayMs <= 0) {
    playVoicePrompt(prompt);
    return;
  }
  delayedTimer = window.setTimeout(() => {
    delayedTimer = null;
    playVoicePrompt(prompt);
  }, delayMs);
}

export function clipAudioPath(clipId: VoiceClipId): string {
  return `/audio/${clipId}.mp3`;
}
