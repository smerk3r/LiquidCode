import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/chat_message.dart';

class AiService {
  Future<String> send({
    required String baseUrl,
    required String apiKey,
    required String model,
    required List<ChatMessage> messages,
  }) async {
    if (apiKey.trim().isEmpty) {
      throw Exception('Добавь API-ключ в настройках ИИ.');
    }
    final endpoint = Uri.parse(
      '${baseUrl.trim().replaceAll(RegExp(r'/+$'), '')}/chat/completions',
    );
    final response = await http.post(
      endpoint,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${apiKey.trim()}',
      },
      body: jsonEncode({
        'model': model,
        'messages': messages.map((m) => {
          'role': m.role.name,
          'content': m.content,
        }).toList(),
      }),
    ).timeout(const Duration(seconds: 90));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Ошибка ИИ (${response.statusCode}): ${response.body}');
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final content = data['choices']?[0]?['message']?['content'];
    if (content is! String || content.isEmpty) {
      throw Exception('Провайдер вернул пустой ответ.');
    }
    return content;
  }
}
