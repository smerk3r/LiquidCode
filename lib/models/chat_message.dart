enum MessageRole { user, assistant, system }

class ChatMessage {
  const ChatMessage({required this.role, required this.content});
  final MessageRole role;
  final String content;
}
