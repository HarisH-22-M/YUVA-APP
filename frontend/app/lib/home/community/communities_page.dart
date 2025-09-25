import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'api_service.dart';
import 'models.dart';
import 'detail_page.dart';

class CommunitiesPage extends StatefulWidget {
  final String apiBaseUrl;
  const CommunitiesPage({super.key, required this.apiBaseUrl});

  @override
  State<CommunitiesPage> createState() => _CommunitiesPageState();
}

class _CommunitiesPageState extends State<CommunitiesPage> {
  late final CommunityApiService _api = CommunityApiService(baseUrl: widget.apiBaseUrl);
  late Future<List<CommunitySummary>> _future;
  final TextEditingController _joinIdCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _future = _api.fetchCommunities();
  }

  void _refresh() {
    setState(() {
      _future = _api.fetchCommunities();
    });
  }

  Future<void> _createDialog() async {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create community'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Create')),
          ],
        );
      },
    );
    if (created == true) {
      if (nameCtrl.text.trim().isEmpty) return;
      await _api.createCommunity(name: nameCtrl.text.trim(), description: descCtrl.text.trim());
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Communities'), actions: [
        IconButton(onPressed: _createDialog, icon: const Icon(Icons.add))
      ]),
      body: RefreshIndicator(
        onRefresh: () async => _refresh(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _joinIdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Enter community ID to join',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      final idText = _joinIdCtrl.text.trim();
                      if (idText.isEmpty) return;
                      final id = int.tryParse(idText);
                      if (id == null) return;
                      final user = FirebaseAuth.instance.currentUser;
                      final email = user?.email ?? 'guest@example.com';
                      try {
                        await _api.joinCommunity(
                          communityId: id,
                          email: email,
                          displayName: user?.displayName,
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Joined community')),
                          );
                        }
                        _joinIdCtrl.clear();
                        _refresh();
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Join failed: $e')),
                          );
                        }
                      }
                    },
                    child: const Text('Join'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<List<CommunitySummary>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final items = snapshot.data ?? const [];
                  if (items.isEmpty) {
                    return const Center(child: Text('No communities yet. Create or join one!'));
                  }
                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final c = items[index];
                      return ListTile(
                        title: Text(c.name),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (c.description != null && c.description!.isNotEmpty)
                              Text(c.description!),
                            const SizedBox(height: 4),
                            Text(
                              'Community ID: ${c.id}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final user = FirebaseAuth.instance.currentUser;
                          final email = user?.email ?? 'guest@example.com';
                          await Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => CommunityDetailPage(
                              apiBaseUrl: widget.apiBaseUrl,
                              summary: c,
                              currentEmail: email,
                              displayName: user?.displayName,
                            ),
                          ));
                          _refresh();
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}


