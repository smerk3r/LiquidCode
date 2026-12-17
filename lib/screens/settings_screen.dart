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
  final key = TextEditingController();
  final model = TextEditingController();
  bool ready = false;
  bool obscure = true;

  @override
  void initState() {
    super.initState();
    service.load().then((v) {
      if (!mounted) return;
      base.text = v['baseUrl']!;
      key.text = v['apiKey']!;
      model.text = v['model']!;
      setState(() => ready = true);
    });
  }

  @override
  void dispose() {
    base.dispose(); key.dispose(); model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(title: const Text('Настройки ИИ')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Подключение OpenAI-совместимого API',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        const Text('Укажи адрес API, ключ и название модели. Данные хранятся локально на этом устройстве.'),
        const SizedBox(height: 22),
        TextField(controller: base, decoration: const InputDecoration(labelText: 'API Base URL')),
        const SizedBox(height: 14),
        TextField(controller: model, decoration: const InputDecoration(labelText: 'Модель')),
        const SizedBox(height: 14),
        TextField(
          controller: key, obscureText: obscure,
          decoration: InputDecoration(
            labelText: 'API-ключ',
            suffixIcon: IconButton(
              onPressed: () => setState(() => obscure = !obscure),
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
            ),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () async {
            await service.save(baseUrl: base.text, apiKey: key.text, model: model.text);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Настройки сохранены')),
              );
            }
          },
          icon: const Icon(Icons.save_outlined),
          label: const Text('Сохранить настройки'),
        ),
        const SizedBox(height: 12),
        const Text('Совет: не отправляй свой API-ключ другим людям и не добавляй его в GitHub.',
          style: TextStyle(color: Colors.orangeAccent)),
      ]),
    );
  }
}
