import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';
import 'models.dart';

class CommunityDetailPage extends StatefulWidget {
  final String apiBaseUrl;
  final CommunitySummary summary;
  final String currentEmail;
  final String? displayName;

  const CommunityDetailPage({
    super.key,
    required this.apiBaseUrl,
    required this.summary,
    required this.currentEmail,
    this.displayName,
  });

  @override
  State<CommunityDetailPage> createState() => _CommunityDetailPageState();
}

class _CommunityDetailPageState extends State<CommunityDetailPage> {
  late final CommunityApiService _api = CommunityApiService(baseUrl: widget.apiBaseUrl);
  late Future<List<CommunityMessage>> _messagesFuture;
  final TextEditingController _messageCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _ensureJoined();
    _messagesFuture = _api.fetchMessages(widget.summary.id);
  }

  Future<void> _ensureJoined() async {
    try {
      await _api.joinCommunity(
        communityId: widget.summary.id,
        email: widget.currentEmail,
        displayName: widget.displayName ?? FirebaseAuth.instance.currentUser?.displayName,
      );
    } catch (_) {}
  }

  void _refresh() {
    setState(() {
      _messagesFuture = _api.fetchMessages(widget.summary.id);
    });
  }

  Future<void> _send() async {
    final text = _messageCtrl.text.trim();
    if (text.isEmpty) return;
    await _api.sendMessage(
      communityId: widget.summary.id,
      email: widget.currentEmail,
      displayName: widget.displayName,
      content: text,
    );
    _messageCtrl.clear();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.summary.name)),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: FutureBuilder<List<CommunityMessage>>(
                future: _messagesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final msgs = snapshot.data ?? const [];
                  if (msgs.isEmpty) {
                    return const Center(child: Text('No messages yet. Say hi!'));
                  }
                  return ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: msgs.length,
                    itemBuilder: (context, i) {
                      final m = msgs[i];
                      final isMine = m.userEmail == widget.currentEmail;
                      return Align(
                        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: isMine ? const Color(0xFF42A5F5) : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isMine)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Text(
                                    m.userDisplayName ?? m.userEmail ?? 'member',
                                    style: TextStyle(
                                      color: isMine ? Colors.white70 : Colors.grey.shade700,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              Text(
                                m.content,
                                style: TextStyle(color: isMine ? Colors.white : Colors.black87),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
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
                      controller: _messageCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Message',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: _send,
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


