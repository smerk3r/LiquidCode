import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final service = SettingsService();
  final base = TextEditingController();
  final model = TextEditingController();
  bool ready = false;

  @override
  void initState() {
    super.initState();
    service.load().then((v) {
      if (!mounted) return;
      base.text = v['baseUrl']!;
      model.text = v['model']!;
      setState(() => ready = true);
    });
  }

  @override
  void dispose() {
    base.dispose();
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки LiquidCode')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Локальный ИИ без API-ключа',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('LiquidCode подключается к Ollama на этом устройстве. Ключ, регистрация и платная подписка не нужны.'),
        const SizedBox(height: 22),
        TextField(
          controller: base,
          decoration: const InputDecoration(labelText: 'Адрес локального сервера'),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: model,
          decoration: const InputDecoration(labelText: 'Название модели'),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () async {
            await service.save(baseUrl: base.text, apiKey: '', model: model.text);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Настройки сохранены')),
              );
            }
          },
          icon: const Icon(Icons.save_outlined),
          label: const Text('Сохранить'),
        ),
        const SizedBox(height: 20),
        const Text('Первый запуск на Windows',
          style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const SelectableText('1. Установи Ollama с https://ollama.com\n2. Открой терминал и выполни: ollama run qwen2.5:3b\n3. Дождись загрузки модели. После этого оставь Ollama запущенной и возвращайся в LiquidCode.'),
        const SizedBox(height: 10),
        const Text('Модель работает локально. Скорость зависит от компьютера и объёма оперативной памяти.',
          style: TextStyle(color: Colors.white60)),
      ]),
    );
  }
}
