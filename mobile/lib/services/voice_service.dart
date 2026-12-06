import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'voice_text_normalizer.dart';

class VoiceService {
  VoiceService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  FlutterTts? _tts;
  bool _initialized = false;
  bool _isSpeaking = false;
  bool _hasSpokenOnce = false;
  bool _startingNewUtterance = false;
  int _speakEpoch = 0;
  Timer? _delayedSpeakTimer;
  String? lastSpokenText;
  ValueChanged<bool>? onSpeakingChanged;

  bool get isSpeaking => _isSpeaking;

  void _setSpeaking(bool value) {
    if (_isSpeaking == value) return;
    _isSpeaking = value;
    onSpeakingChanged?.call(value);
  }

  Future<void> _selectBestIndonesianVoice(FlutterTts tts) async {
    try {
      final dynamic rawVoices =
          await tts.getVoices.timeout(const Duration(milliseconds: 250));
      if (rawVoices is! List<dynamic>) return;
      final List<Map<String, String>> idVoices = <Map<String, String>>[];
      for (final dynamic entry in rawVoices) {
        if (entry is Map) {
          final String name = (entry['name'] ?? '').toString();
          final String locale = (entry['locale'] ?? '').toString();
          if (name.isNotEmpty && locale.toLowerCase().startsWith('id')) {
            idVoices.add(<String, String>{'name': name, 'locale': locale});
          }
        }
      }
      if (idVoices.isEmpty) return;

      Map<String, String> chosen = idVoices.first;
      for (final Map<String, String> v in idVoices) {
        final String lower = v['name']!.toLowerCase();
        if (lower.contains('network') ||
            lower.contains('wavenet') ||
            lower.contains('neural') ||
            lower.contains('idc') ||
            lower.contains('ide') ||
            lower.contains('dfz')) {
          chosen = v;
          break;
        }
      }
      await tts.setVoice(chosen);
      debugPrint(
        '[VoiceService] selected voice: ${chosen['name']} (${chosen['locale']})',
      );
    } catch (_) {
      // Fall back silently to engine default id-ID voice.
    }
  }

  Future<void> _ensureConfigured(FlutterTts tts) async {
    if (_initialized) return;
    _initialized = true;
    tts.setStartHandler(() {
      _startingNewUtterance = false;
      if (_speakEpoch > 0) {
        _setSpeaking(true);
      }
    });
    tts.setCompletionHandler(() {
      if (_startingNewUtterance) return;
      _setSpeaking(false);
    });
    tts.setCancelHandler(() {
      if (_startingNewUtterance) return;
      _setSpeaking(false);
    });
    tts.setErrorHandler((_) {
      _startingNewUtterance = false;
      _setSpeaking(false);
    });
    await tts.setLanguage('id-ID');
    await _selectBestIndonesianVoice(tts);
    await tts.setSpeechRate(0.51);
    await tts.setPitch(1.0);
    await tts.setVolume(1.0);
  }

  Future<void> speak(String text) async {
    _delayedSpeakTimer?.cancel();
    _delayedSpeakTimer = null;
    final String normalized = normalizeSpeechText(text);
    if (normalized.isEmpty) {
      _setSpeaking(false);
      return;
    }
    final int epoch = ++_speakEpoch;
    lastSpokenText = normalized;
    _setSpeaking(true);
    if (!enabledPlatformCalls) return;

    _startingNewUtterance = true;
    try {
      final FlutterTts tts = _tts ??= FlutterTts();
      await _ensureConfigured(tts);
      if (epoch != _speakEpoch) return;
      if (_hasSpokenOnce) {
        await tts.stop();
        if (epoch != _speakEpoch) return;
      }
      _hasSpokenOnce = true;
      await tts.speak(normalized);
    } on MissingPluginException {
      _startingNewUtterance = false;
      _setSpeaking(false);
    } catch (_) {
      _startingNewUtterance = false;
      _setSpeaking(false);
    }
  }

  /// Sequences a spoken announcement cleanly after a chime delay; cancelled by [stop] or [speak].
  Future<void> speakAfterDelay(String text, Duration delay) async {
    _delayedSpeakTimer?.cancel();
    final String normalized = normalizeSpeechText(text);
    if (normalized.isEmpty) return;
    if (!enabledPlatformCalls || delay <= Duration.zero) {
      await speak(normalized);
      return;
    }
    final Completer<void> completer = Completer<void>();
    _delayedSpeakTimer = Timer(delay, () async {
      _delayedSpeakTimer = null;
      await speak(normalized);
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Future<void> stop() async {
    _speakEpoch += 1;
    _startingNewUtterance = false;
    _delayedSpeakTimer?.cancel();
    _delayedSpeakTimer = null;
    _setSpeaking(false);
    if (!enabledPlatformCalls || _tts == null) return;
    try {
      await _tts!.stop();
    } on MissingPluginException {
      // Ignore missing platform channel during tests.
    } catch (_) {
      // Ignore stop errors.
    }
  }
}
