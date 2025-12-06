import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool enabled = true;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      await _tts.setLanguage('pt-BR');
    } catch (_) {
      // Se pt-BR não estiver disponível, usa o padrão do sistema
    }
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  void setEnabled(bool v) {
    enabled = v;
  }

  Future<void> speak(String text) async {
    if (!enabled) return;
    await init();
    try {
      await _tts.stop();
    } catch (_) {}
    await _tts.speak(text);
  }

  Future<void> dispose() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
