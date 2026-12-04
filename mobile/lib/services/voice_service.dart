import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  VoiceService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  FlutterTts? _tts;
  String? lastSpokenText;

  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    lastSpokenText = trimmed;
    if (!enabledPlatformCalls) return;
    try {
      _tts ??= FlutterTts();
      await _tts!.stop();
      await _tts!.setLanguage('id-ID');
      await _tts!.setSpeechRate(0.45);
      await _tts!.speak(trimmed);
    } on MissingPluginException {
      // Gracefully skip on platforms or unit tests without native TTS channel.
    } catch (_) {
      // Ignore platform TTS engine errors safely.
    }
  }

  Future<void> stop() async {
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
