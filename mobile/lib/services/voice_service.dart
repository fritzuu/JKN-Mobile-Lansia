import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService {
  VoiceService({this.enabledPlatformCalls = true});

  final bool enabledPlatformCalls;
  FlutterTts? _tts;
  bool _handlersRegistered = false;
  bool _isSpeaking = false;
  String? lastSpokenText;
  ValueChanged<bool>? onSpeakingChanged;

  bool get isSpeaking => _isSpeaking;

  void _setSpeaking(bool value) {
    if (_isSpeaking == value) return;
    _isSpeaking = value;
    onSpeakingChanged?.call(value);
  }

  void _ensureHandlers(FlutterTts tts) {
    if (_handlersRegistered) return;
    _handlersRegistered = true;
    tts.setCompletionHandler(() => _setSpeaking(false));
    tts.setCancelHandler(() => _setSpeaking(false));
    tts.setErrorHandler((_) => _setSpeaking(false));
  }

  Future<void> speak(String text) async {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) return;
    lastSpokenText = trimmed;
    _setSpeaking(true);
    if (!enabledPlatformCalls) return;
    try {
      _tts ??= FlutterTts();
      _ensureHandlers(_tts!);
      await _tts!.stop();
      await _tts!.setLanguage('id-ID');
      await _tts!.setSpeechRate(0.45);
      await _tts!.speak(trimmed);
    } on MissingPluginException {
      _setSpeaking(false);
    } catch (_) {
      _setSpeaking(false);
    }
  }

  Future<void> stop() async {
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
