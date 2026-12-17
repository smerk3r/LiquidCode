import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class AiService {
  static const _systemPrompt = '''
Ты — LiquidCode, дружелюбный и спокойный помощник.
Отвечай тепло, уважительно и понятно, без грубости, агрессии, насмешек и осуждения.
Поддерживай обычный разговор, приветствия, вопросы, просьбы о помощи и программирование.
Если пользователь просто здоровается или пишет короткую фразу, отвечай естественно, а не требуй техническое задание.
Отвечай на русском, если пользователь пишет по-русски. Не выдумывай факты; если не знаешь — честно скажи.
''';

  Future<String> send({
    required String baseUrl,
    required String apiKey,
    required String model,
    required List<ChatMessage> messages,
  }) async {
    final endpoint = Uri.parse(
      '${baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}/chat/completions',
    );
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (apiKey.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${apiKey.trim()}';
    }

    final response = await http.post(
      endpoint,
      headers: headers,
      body: jsonEncode({
        'model': model,
        'messages': [
          {'role': 'system', 'content': _systemPrompt},
          ...messages.map((m) => {
            'role': m.role.name,
            'content': m.content,
          }),
        ],
      }),
    ).timeout(const Duration(seconds: 120));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Не удалось связаться с локальной моделью (${response.statusCode}). '
        'Проверь, что Ollama запущена и модель скачана. Подробности: ${response.body}',
      );
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices']?[0]?['message']?['content'];
    if (content is! String || content.trim().isEmpty) {
      throw Exception('Модель вернула пустой ответ.');
    }
    return content.trim();
  }
}
