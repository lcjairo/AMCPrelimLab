import 'package:flutter/material.dart';
import '../app_scope.dart';
import '../models/chat_message.dart';
import '../models/persona.dart';
import '../services/gemini_service.dart';
import '../services/storage_service.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final Persona persona;
  const ChatScreen({super.key, required this.persona});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  final scroll = ScrollController();

  List<ChatMessage> messages = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _loadChat();
  }

  Future<void> _loadChat() async {
    messages = await StorageService.loadChat(widget.persona.id);
    setState(() {});
    _scrollDown();
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!scroll.hasClients) return;
      scroll.animateTo(
        scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _send() async {
    final text = controller.text.trim();
    if (text.isEmpty || loading) return;

    setState(() {
      loading = true;
      messages.add(ChatMessage(text: text, role: 'user', timestamp: DateTime.now()));
      controller.clear();
    });
    _scrollDown();

    final app = AppScope.of(context);

    final reply = await GeminiService.sendMessage(
      userText: text,
      personaPrompt: widget.persona.systemPrompt,
      lang: app.lang,
    );

    setState(() {
      messages.add(ChatMessage(text: reply, role: 'model', timestamp: DateTime.now()));
      loading = false;
    });

    await StorageService.saveChat(widget.persona.id, messages);
    _scrollDown();
  }

  Future<void> _saveNote(ChatMessage m) async {
    await StorageService.addNote(
      personaId: widget.persona.id,
      personaName: widget.persona.name,
      text: m.text,
      role: m.role,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to Notes')),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.persona;
    final app = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        backgroundColor: p.color.withOpacity(0.12),
        actions: [
          IconButton(
            tooltip: app.t('Clear chat', 'Burahin ang chat'),
            icon: const Icon(Icons.delete),
            onPressed: () async {
              await StorageService.clearChat(p.id);
              setState(() => messages.clear());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                final isUser = m.role == 'user';
                return MessageBubble(
                  message: m,
                  isUser: isUser,
                  userColor: p.color,
                  onLongPress: () => _saveNote(m),
                );
              },
            ),
          ),
          InputBar(
            controller: controller,
            onSend: _send,
            loading: loading,
            hint: app.t('Message ${p.name}...', 'I-message ang ${p.name}...'),
          ),
        ],
      ),
    );
  }
}
