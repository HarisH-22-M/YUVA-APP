import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';

class ChatMessageItem {
  final String role; // 'user' or 'assistant'
  final String text;
  ChatMessageItem(this.role, this.text);
}

class ChatBotPage extends StatefulWidget {
  final String apiBaseUrl;
  const ChatBotPage({super.key, required this.apiBaseUrl});

  @override
  State<ChatBotPage> createState() => _ChatBotPageState();
}

class _ChatBotPageState extends State<ChatBotPage> {
  late final CommunityApiService _api = CommunityApiService(baseUrl: widget.apiBaseUrl);
  final List<ChatMessageItem> _messages = [];
  final TextEditingController _ctrl = TextEditingController();
  bool _sending = false;

  Future<void> _send() async {
    final prompt = _ctrl.text.trim();
    if (prompt.isEmpty || _sending) return;
    setState(() {
      _messages.add(ChatMessageItem('user', prompt));
      _sending = true;
    });
    _ctrl.clear();
    final user = FirebaseAuth.instance.currentUser;
    try {
      final res = await _api.chat(prompt: prompt, userEmail: user?.email, userName: user?.displayName);
      final reply = (res['reply'] as String?)?.trim();
      if (reply != null && reply.isNotEmpty) {
        setState(() {
          _messages.add(ChatMessageItem('assistant', reply));
        });
      }
    } catch (e) {
      setState(() {
        _messages.add(ChatMessageItem('assistant', 'Sorry, I had an issue: $e'));
      });
    } finally {
      setState(() {
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assistant')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                final isUser = m.role == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF42A5F5) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(color: isUser ? Colors.white : Colors.black87),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      decoration: const InputDecoration(
                        hintText: 'Ask me anything',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                    label: const Text('Send'),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
