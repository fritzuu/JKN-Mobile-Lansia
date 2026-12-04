import type { VoiceClipId, VoicePrompt } from '../schemas/jknSchemas.ts';

export interface SpeechResult {
  supported: boolean;
  spoken: boolean;
  source: 'audio' | 'tts' | 'none';
}

let activeAudio: HTMLAudioElement | null = null;
let activeUtterance: SpeechSynthesisUtterance | null = null;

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
    return false;
  }
  try {
    const synth = window.speechSynthesis;
    if (synth.speaking || synth.pending) {
      synth.cancel();
    }
    const trimmed = text.trim();
    const normalized = /[.!?]$/.test(trimmed) ? trimmed : `${trimmed}.`;
    const utterance = new SpeechSynthesisUtterance(normalized);
    utterance.lang = 'id-ID';
    utterance.rate = 1.0;

    const allVoices = typeof synth.getVoices === 'function' ? synth.getVoices() : [];
    const idVoices = allVoices.filter((v) => v.lang.toLowerCase().startsWith('id'));
    const localVoice = idVoices.find((v) => v.localService) ?? idVoices[0];
    if (localVoice) {
      utterance.voice = localVoice;
    }

    utterance.onend = () => {
      if (activeUtterance === utterance) {
        activeUtterance = null;
      }
    };
    activeUtterance = utterance;
    synth.speak(utterance);
    return true;
  } catch {
    return false;
  }
}

export function stopSpeaking(): void {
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
}

/**
 * Hybrid voice engine: plays clean pre-rendered MP3 clips for default prompts and
 * switches to dynamic speech synthesis when speaking custom-registered names/contacts.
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
      audio.onended = () => {
        if (activeAudio === audio) {
          activeAudio = null;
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

export function clipAudioPath(clipId: VoiceClipId): string {
  return `/audio/${clipId}.mp3`;
}
