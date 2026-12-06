import { afterEach, describe, expect, it, vi } from 'vitest';
import { VoiceClipIdSchema } from '../schemas/jknSchemas.ts';
import {
  clipAudioPath,
  normalizeSpeechText,
  playVoicePrompt,
  stopSpeaking,
  subscribeSpeakingState,
} from '../services/speechService.ts';

class MockSpeechSynthesisUtterance {
  text: string;
  lang = '';
  rate = 1;
  onend: (() => void) | null = null;

  constructor(text: string) {
    this.text = text;
  }
}

describe('speechService (pre-rendered MP3 audio clips)', () => {
  afterEach(() => {
    stopSpeaking();
    vi.unstubAllGlobals();
    delete (window as { speechSynthesis?: SpeechSynthesis }).speechSynthesis;
  });

  it('maps every VoiceClipId to a valid /audio/{id}.mp3 asset path', () => {
    expect(VoiceClipIdSchema.options).toHaveLength(16);
    for (const clipId of VoiceClipIdSchema.options) {
      expect(clipAudioPath(clipId)).toBe(`/audio/${clipId}.mp3`);
    }
  });

  it('plays pre-rendered MP3 via Audio element and stops cleanly', () => {
    const playMock = vi.fn().mockResolvedValue(undefined);
    const pauseMock = vi.fn();
    let constructedSrc = '';

    class MockAudio {
      src: string;
      preload = '';
      currentTime = 1.2;
      onended: (() => void) | null = null;
      onerror: (() => void) | null = null;

      constructor(src: string) {
        this.src = src;
        constructedSrc = src;
      }

      play = playMock;
      pause = pauseMock;
    }

    vi.stubGlobal('Audio', MockAudio);

    const res = playVoicePrompt({
      clipId: 'voice-enabled',
      text: 'Panduan suara diaktifkan.',
    });

    expect(res).toEqual({ supported: true, spoken: true, source: 'audio' });
    expect(constructedSrc).toBe('/audio/voice-enabled.mp3');
    expect(playMock).toHaveBeenCalledTimes(1);

    stopSpeaking();
    expect(pauseMock).toHaveBeenCalledTimes(1);
  });

  it('falls back to Web Speech API gracefully if Audio playback fails', async () => {
    const speak = vi.fn();
    vi.stubGlobal('SpeechSynthesisUtterance', MockSpeechSynthesisUtterance);
    Object.defineProperty(window, 'speechSynthesis', {
      configurable: true,
      value: {
        speaking: false,
        pending: false,
        speak,
        cancel: vi.fn(),
      },
    });

    class FailingAudio {
      preload = '';
      currentTime = 0;
      onended: (() => void) | null = null;
      onerror: (() => void) | null = null;
      play = vi.fn().mockRejectedValue(new Error('NotAllowedError'));
      pause = vi.fn();
    }

    vi.stubGlobal('Audio', FailingAudio);

    playVoicePrompt({
      clipId: 'card-copied',
      text: 'Nomor kartu berhasil disalin.',
    });

    await Promise.resolve();
    expect(speak).toHaveBeenCalledTimes(1);
  });

  it('normalizes JKN abbreviations, queue codes, and clock ranges for natural TTS', () => {
    expect(
      normalizeSpeechText('Antrean P-009 pukul 08:00 - 11:30 WIB di FKTP dr. Salman Sp.PD'),
    ).toBe(
      'Antrean P, 9 pukul 8 sampai 11 lewat 30 di Klinik dokter Salman spesialis penyakit dalam',
    );
    expect(
      normalizeSpeechText('Rujukan A-014 ke FKRTL RSUD lewat BPJS JKN'),
    ).toBe(
      'Rujukan A, 14 ke Rumah Sakit Rumah Sakit Umum Daerah lewat BPJS JKN',
    );
  });

  it('notifies subscribers when speech starts and stops', () => {
    const events: boolean[] = [];
    const unsubscribe = subscribeSpeakingState((s) => events.push(s));

    vi.stubGlobal('SpeechSynthesisUtterance', MockSpeechSynthesisUtterance);
    Object.defineProperty(window, 'speechSynthesis', {
      configurable: true,
      value: {
        speaking: false,
        pending: false,
        speak: vi.fn(),
        cancel: vi.fn(),
      },
    });

    playVoicePrompt({ forceDynamicTts: true, text: 'Halo pasien.' });
    stopSpeaking();
    unsubscribe();

    expect(events).toEqual([true, false]);
  });
});
