import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/settings_service.dart';
import '../theme/liquid_theme.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final prompt = TextEditingController();
  final scroll = ScrollController();
  final ai = AiService();
  final settings = SettingsService();
  final messages = <ChatMessage>[];
  bool busy = false;

  @override
  void dispose() {
    prompt.dispose(); scroll.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final text = prompt.text.trim();
    if (text.isEmpty || busy) return;
    prompt.clear();
    setState(() {
      messages.add(ChatMessage(role: MessageRole.user, content: text));
      busy = true;
    });
    try {
      final cfg = await settings.load();
      final answer = await ai.send(
        baseUrl: cfg['baseUrl']!, apiKey: cfg['apiKey']!, model: cfg['model']!,
        messages: List.of(messages),
      );
      if (mounted) setState(() => messages.add(
        ChatMessage(role: MessageRole.assistant, content: answer)));
    } catch (e) {
      if (mounted) setState(() => messages.add(
        ChatMessage(role: MessageRole.assistant, content: 'Не удалось получить ответ: $e')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 760;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF18213B), LiquidTheme.background, Color(0xFF101A2D)],
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            _topBar(context),
            Expanded(
              child: Row(children: [
                if (wide) _sidebar(),
                Expanded(child: _workspace()),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
    child: Row(children: [
      Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(colors: [LiquidTheme.accent, LiquidTheme.cyan]),
        ),
        child: const Icon(Icons.code_rounded, color: Color(0xFF101426)),
      ),
      const SizedBox(width: 12),
      const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('LiquidCode', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        Text('AI development studio', style: TextStyle(fontSize: 11, color: Colors.white60)),
      ]),
      const Spacer(),
      IconButton(
        tooltip: 'Настройки ИИ',
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const SettingsScreen())),
        icon: const Icon(Icons.tune_rounded),
      ),
      const SizedBox(width: 4),
      const CircleAvatar(radius: 17, child: Icon(Icons.person_outline, size: 18)),
    ]),
  );

  Widget _sidebar() => Container(
    width: 230,
    margin: const EdgeInsets.fromLTRB(16, 8, 8, 16),
    padding: const EdgeInsets.all(16),
    decoration: _glass(),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('WORKSPACE', style: TextStyle(fontSize: 11, letterSpacing: 1.5, color: Colors.white54)),
      const SizedBox(height: 16),
      _sideItem(Icons.add_circle_outline, 'Новый проект', true),
      _sideItem(Icons.folder_outlined, 'Мои проекты'),
      _sideItem(Icons.history, 'История чатов'),
      const Spacer(),
      _sideItem(Icons.settings_outlined, 'Настройки'),
      const Text('LiquidCode 1.0.0', style: TextStyle(color: Colors.white38, fontSize: 11)),
    ]),
  );

  Widget _sideItem(IconData icon, String label, [bool active = false]) => Container(
    margin: const EdgeInsets.only(bottom: 7),
    decoration: BoxDecoration(
      color: active ? LiquidTheme.accent.withOpacity(.18) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
    ),
    child: ListTile(
      dense: true, leading: Icon(icon, size: 19, color: active ? LiquidTheme.cyan : Colors.white70),
      title: Text(label, style: const TextStyle(fontSize: 13)),
      onTap: () {},
    ),
  );

  Widget _workspace() => Padding(
    padding: const EdgeInsets.fromLTRB(8, 8, 16, 16),
    child: Container(
      decoration: _glass(),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            const Icon(Icons.auto_awesome, color: LiquidTheme.cyan),
            const SizedBox(width: 10),
            const Text('AI Assistant', style: TextStyle(fontWeight: FontWeight.w700)),
            const Spacer(),
            _pill('Ready'),
          ]),
        ),
        const Divider(height: 1, color: Colors.white12),
        Expanded(child: messages.isEmpty ? _welcome() : _messageList()),
        if (busy) const LinearProgressIndicator(minHeight: 2),
        _composer(),
      ]),
    ),
  );

  Widget _welcome() => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 76, height: 76,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: LiquidTheme.accent.withOpacity(.16),
            boxShadow: [BoxShadow(color: LiquidTheme.accent.withOpacity(.22), blurRadius: 35)],
          ),
          child: const Icon(Icons.auto_awesome, size: 34, color: LiquidTheme.cyan),
        ),
        const SizedBox(height: 22),
        const Text('Что будем создавать?', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
        const SizedBox(height: 9),
        const Text('Опиши идею — LiquidCode поможет написать код, спроектировать приложение или найти ошибку.',
          textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, height: 1.5)),
        const SizedBox(height: 22),
        Wrap(spacing: 9, runSpacing: 9, alignment: WrapAlignment.center, children: [
          _suggest('Создай сайт-портфолио'),
          _suggest('Напиши Python-скрипт'),
          _suggest('Найди ошибку в коде'),
        ]),
      ]),
    ),
  );

  Widget _suggest(String text) => ActionChip(
    label: Text(text, style: const TextStyle(fontSize: 12)),
    onPressed: () { prompt.text = text; send(); },
    backgroundColor: Colors.white.withOpacity(.07),
    side: BorderSide(color: Colors.white.withOpacity(.12)),
  );

  Widget _messageList() => ListView.builder(
    controller: scroll,
    padding: const EdgeInsets.all(18),
    itemCount: messages.length,
    itemBuilder: (_, i) {
      final m = messages[i];
      final user = m.role == MessageRole.user;
      return Align(
        alignment: user ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 760),
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: user ? LiquidTheme.accent.withOpacity(.20) : Colors.white.withOpacity(.065),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(.09)),
          ),
          child: SelectableText(m.content, style: const TextStyle(height: 1.5)),
        ),
      );
    },
  );

  Widget _composer() => Padding(
    padding: const EdgeInsets.all(16),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Expanded(child: TextField(
        controller: prompt, minLines: 1, maxLines: 5,
        onSubmitted: (_) => send(),
        decoration: const InputDecoration(
          hintText: 'Опиши, какой код нужно написать...',
          prefixIcon: Icon(Icons.add, color: Colors.white54),
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        ),
      )),
      const SizedBox(width: 10),
      SizedBox(height: 52, width: 52, child: FilledButton(
        onPressed: busy ? null : send,
        style: FilledButton.styleFrom(padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.arrow_upward_rounded),
      )),
    ]),
  );

  Widget _pill(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.green.withOpacity(.13), borderRadius: BorderRadius.circular(30)),
    child: Text(text, style: const TextStyle(color: Colors.greenAccent, fontSize: 11)),
  );

  BoxDecoration _glass() => BoxDecoration(
    color: LiquidTheme.panel,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: Colors.white.withOpacity(.12)),
    boxShadow: [BoxShadow(color: Colors.black.withOpacity(.18), blurRadius: 30, offset: const Offset(0, 12))],
  );
}
