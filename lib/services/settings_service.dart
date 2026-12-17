import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _baseUrlKey = 'ai_base_url';
  static const _apiKeyKey = 'ai_api_key';
  static const _modelKey = 'ai_model';

  Future<Map<String, String>> load() async {
    final p = await SharedPreferences.getInstance();
    return {
      'baseUrl': p.getString(_baseUrlKey) ?? 'https://api.openai.com/v1',
      'apiKey': p.getString(_apiKeyKey) ?? '',
      'model': p.getString(_modelKey) ?? 'gpt-4o-mini',
    };
  }

  Future<void> save({
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_baseUrlKey, baseUrl.trim());
    await p.setString(_apiKeyKey, apiKey.trim());
    await p.setString(_modelKey, model.trim());
  }
}
