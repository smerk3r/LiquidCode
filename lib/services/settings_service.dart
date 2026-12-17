import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _baseUrlKey = 'ai_base_url';
  static const _modelKey = 'ai_model';

  Future<Map<String, String>> load() async {
    final p = await SharedPreferences.getInstance();
    return {
      'baseUrl': p.getString(_baseUrlKey) ?? 'http://localhost:11434/v1',
      'apiKey': '',
      'model': p.getString(_modelKey) ?? 'qwen2.5:3b',
    };
  }

  Future<void> save({
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_baseUrlKey, baseUrl.trim());
    await p.setString(_modelKey, model.trim());
    // Remove any legacy key left by older versions of LiquidCode.
    await p.remove('ai_api_key');
  }
}
