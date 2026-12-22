import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceSettings {
  final bool autoSpeak;
  final double speechRate; // 0.2 - 1.0
  final double pitch; // 0.6 - 1.6
  final String language;

  const VoiceSettings({
    this.autoSpeak = false,
    this.speechRate = 0.52,
    this.pitch = 1.08,
    this.language = 'zh-CN',
  });

  VoiceSettings copyWith({
    bool? autoSpeak,
    double? speechRate,
    double? pitch,
    String? language,
  }) {
    return VoiceSettings(
      autoSpeak: autoSpeak ?? this.autoSpeak,
      speechRate: speechRate ?? this.speechRate,
      pitch: pitch ?? this.pitch,
      language: language ?? this.language,
    );
  }
}

/// 统一语音输入 (STT) 与语音合成 (TTS) 服务
/// - 默认使用手机系统引擎（离线/零 API 成本）
/// - 预留扩展点：可替换为 Edge-TTS / SiliconFlow / CosyVoice / Fish Audio 实现定制征酱声线
class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _sttInitialized = false;
  bool _ttsInitialized = false;

  Future<bool> initStt() async {
    if (_sttInitialized) return true;
    try {
      _sttInitialized = await _stt.initialize(
        onError: (err) => debugPrint('STT error: ${err.errorMsg}'),
        onStatus: (status) => debugPrint('STT status: $status'),
      );
      return _sttInitialized;
    } catch (e) {
      debugPrint('STT init failed: $e');
      return false;
    }
  }

  Future<void> startListening({
    required void Function(String recognizedText, bool isFinal) onResult,
    String localeId = 'zh_CN',
  }) async {
    final ok = await initStt();
    if (!ok) return;
    await _tts.stop(); // 避免说话时被自己的 TTS 干扰
    await _stt.listen(
      localeId: localeId,
      listenOptions: SpeechListenOptions(partialResults: true),
      onResult: (res) {
        onResult(res.recognizedWords, res.finalResult);
      },
    );
  }

  Future<void> stopListening() async {
    if (_stt.isListening) {
      await _stt.stop();
    }
  }

  bool get isListening => _stt.isListening;

  Future<void> _ensureTts(VoiceSettings settings) async {
    if (!_ttsInitialized) {
      await _tts.awaitSpeakCompletion(true);
      _ttsInitialized = true;
    }
    await _tts.setLanguage(settings.language);
    await _tts.setSpeechRate(settings.speechRate);
    await _tts.setPitch(settings.pitch);
  }

  /// 清理 Markdown 与 `//` 内部注释后再朗读，避免读出符号噪音
  String sanitizeForSpeech(String raw) {
    var text = raw;
    text = text.replaceAll(RegExp(r'```[\s\S]*?```'), '（此处包含一段代码）');
    text = text.replaceAll(RegExp(r'`([^`]+)`'), r'$1');
    text = text.replaceAll(RegExp(r'\*\*|__|~~|#'), '');
    text = text.replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    return text;
  }

  Future<void> speak(String rawText, VoiceSettings settings) async {
    final cleaned = sanitizeForSpeech(rawText);
    if (cleaned.isEmpty) return;
    try {
      await _ensureTts(settings);
      await _tts.stop();
      await _tts.speak(cleaned);
    } catch (e) {
      debugPrint('TTS speak failed: $e');
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
