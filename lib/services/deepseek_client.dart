import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/loji_models.dart';

class StreamChunk {
  final String contentDelta;
  final String reasoningDelta;

  const StreamChunk({this.contentDelta = '', this.reasoningDelta = ''});
}

class DeepSeekClient {
  Uri _buildCompletionsUri(String baseUrl) {
    final trimmed = baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    if (trimmed.endsWith('/chat/completions')) {
      return Uri.parse(trimmed);
    }
    if (trimmed.endsWith('/v1')) {
      return Uri.parse('$trimmed/chat/completions');
    }
    return Uri.parse('$trimmed/chat/completions');
  }

  Map<String, String> _headers(String apiKey) => {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${apiKey.trim()}',
      };

  Future<String> testConnection(DeepSeekConfig config) async {
    if (!config.isConfigured) {
      return '请先填写 Base URL 与 API Key。';
    }
    try {
      final resp = await http
          .post(
            _buildCompletionsUri(config.baseUrl),
            headers: _headers(config.apiKey),
            body: jsonEncode({
              'model': config.model.trim(),
              'messages': [
                {'role': 'user', 'content': 'ping'}
              ],
              'max_tokens': 8,
              'stream': false,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return 'OK // 链路连通 (${resp.statusCode})';
      }
      return '连接失败 HTTP ${resp.statusCode}: ${resp.body}';
    } catch (e) {
      return '网络异常: $e';
    }
  }

  Stream<StreamChunk> streamChat({
    required DeepSeekConfig config,
    required String systemPrompt,
    required List<ChatMessage> history,
  }) async* {
    final messages = <Map<String, String>>[
      {'role': 'system', 'content': systemPrompt},
      for (final msg in history.where((m) => !m.isError))
        {'role': msg.role, 'content': msg.content},
    ];

    final uri = _buildCompletionsUri(config.baseUrl);
    final payload = jsonEncode({
      'model': config.model.trim(),
      'messages': messages,
      'temperature': config.temperature,
      'max_tokens': config.maxTokens,
      'stream': config.streamEnabled,
    });

    if (!config.streamEnabled) {
      final resp = await http
          .post(uri, headers: _headers(config.apiKey), body: payload)
          .timeout(const Duration(seconds: 60));
      if (resp.statusCode < 200 || resp.statusCode >= 300) {
        throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
      }
      final data = jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>;
      final choice = (data['choices'] as List).first as Map<String, dynamic>;
      final msg = choice['message'] as Map<String, dynamic>;
      yield StreamChunk(
        contentDelta: msg['content'] as String? ?? '',
        reasoningDelta: msg['reasoning_content'] as String? ?? '',
      );
      return;
    }

    final request = http.Request('POST', uri)
      ..headers.addAll(_headers(config.apiKey))
      ..body = payload;

    final client = http.Client();
    try {
      final streamed = await client.send(request).timeout(const Duration(seconds: 60));
      if (streamed.statusCode < 200 || streamed.statusCode >= 300) {
        final errBody = await streamed.stream.bytesToString();
        throw Exception('HTTP ${streamed.statusCode}: $errBody');
      }

      final lineStream = streamed.stream
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final line in lineStream) {
        if (!line.startsWith('data:')) continue;
        final raw = line.substring(5).trim();
        if (raw.isEmpty || raw == '[DONE]') break;
        final json = jsonDecode(raw) as Map<String, dynamic>;
        final choices = json['choices'] as List?;
        if (choices == null || choices.isEmpty) continue;
        final delta = (choices.first as Map<String, dynamic>)['delta'] as Map<String, dynamic>?;
        if (delta == null) continue;
        final content = delta['content'] as String? ?? '';
        final reasoning = delta['reasoning_content'] as String? ?? '';
        if (content.isNotEmpty || reasoning.isNotEmpty) {
          yield StreamChunk(contentDelta: content, reasoningDelta: reasoning);
        }
      }
    } finally {
      client.close();
    }
  }
}
