import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const ChatBot8App());

class ChatBot8App extends StatelessWidget {
  const ChatBot8App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CHAT BOT 8',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
      ),
      home: const ChatPage(),
    );
  }
}

class ChatMessage {
  final String role;
  final String content;
  ChatMessage(this.role, this.content);

  Map<String, String> toJson() => {'role': role, 'content': content};
}

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  String _serverUrl = 'http://10.0.2.2:8000';
  bool _sending = false;

  Future<void> _settings() async {
    final field = TextEditingController(text: _serverUrl);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Conexiune server'),
        content: TextField(
          controller: field,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Adresa serverului',
            hintText: 'http://192.168.1.20:8000',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anulează')),
          FilledButton(onPressed: () => Navigator.pop(context, field.text.trim()), child: const Text('Salvează')),
        ],
      ),
    );
    if (result != null && result.isNotEmpty) {
      setState(() => _serverUrl = result.replaceAll(RegExp(r'/$'), ''));
    }
    field.dispose();
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(ChatMessage('user', text));
      _sending = true;
      _controller.clear();
    });
    _scrollToBottom();

    try {
      final response = await http
          .post(
            Uri.parse('$_serverUrl/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'messages': _messages.map((m) => m.toJson()).toList(),
            }),
          )
          .timeout(const Duration(seconds: 130));

      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        setState(() => _messages.add(ChatMessage('assistant', data['reply'] as String)));
      } else {
        final detail = data is Map ? (data['detail'] ?? 'Eroare de server') : 'Eroare de server';
        _messages.add(ChatMessage('assistant', 'Nu am putut răspunde: $detail'));
      }
    } catch (e) {
      setState(() => _messages.add(ChatMessage(
        'assistant',
        'Nu mă pot conecta la server. Verifică adresa, conexiunea Wi-Fi și dacă serverul rulează.',
      )));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('CHAT BOT 8', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Asistentul tău AI', style: TextStyle(fontSize: 12)),
          ],
        ),
        actions: [
          IconButton(onPressed: _settings, icon: const Icon(Icons.settings_outlined), tooltip: 'Setări'),
        ],
      ),
      body: Column(
        children: [
          if (_messages.isEmpty)
            const Expanded(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome, size: 54, color: Color(0xFF2563EB)),
                      SizedBox(height: 16),
                      Text('Bun venit la CHAT BOT 8', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 8),
                      Text('Cu ce te pot ajuta astăzi?', textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(14),
                itemCount: _messages.length + (_sending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_sending && index == _messages.length) {
                    return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    );
                  }
                  final message = _messages[index];
                  final isUser = message.role == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 330),
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF2563EB) : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: SelectableText(
                        message.content,
                        style: TextStyle(color: isUser ? Colors.white : const Color(0xFF172033), height: 1.35),
                      ),
                    ),
                  );
                },
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Scrie un mesaj...',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send_rounded),
                    tooltip: 'Trimite',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
