import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum RequestStatus { pending, accepted, rejected }

class MeetingRequest {
  final String id;
  final String title;
  final DateTime dateTime;
  final String location;
  final String notes;
  final String senderName;
  final String senderEmail;
  final String senderZone;
  final String senderAvatarUrl;
  RequestStatus status;

  MeetingRequest({
    required this.id,
    required this.title,
    required this.dateTime,
    required this.location,
    required this.notes,
    required this.senderName,
    required this.senderEmail,
    required this.senderZone,
    this.senderAvatarUrl = '',
    this.status = RequestStatus.pending,
  });
}

class RequestsPage extends StatefulWidget {
  const RequestsPage({super.key});

  @override
  State<RequestsPage> createState() => _RequestsPageState();
}

class _RequestsPageState extends State<RequestsPage> {
  final List<MeetingRequest> _requests = [
    MeetingRequest(
      id: 'rq1',
      title: 'Commuting Sync for Route Planning',
      dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
      location: 'T Nagar Metro Entrance Gate 2',
      notes: 'Sync on routes, timings, sharing options; bring latest updates.',
      senderName: 'Meera Nair',
      senderEmail: 'meera.nair@example.com',
      senderZone: 'T Nagar, Chennai',
    ),
    MeetingRequest(
      id: 'rq2',
      title: 'Carpool Meet',
      dateTime: DateTime.now().add(const Duration(days: 2, hours: 3)),
      location: 'OMR Signal',
      notes: 'Daily 9 AM slot discussion.',
      senderName: 'Aarav Kumar',
      senderEmail: 'aarav.kumar@example.com',
      senderZone: 'OMR, Chennai',
    ),
    MeetingRequest(
      id: 'rq3',
      title: 'Route Planning',
      dateTime: DateTime.now().add(const Duration(days: 3, hours: 1)),
      location: 'Velachery MRTS',
      notes: 'Optimize evening commute.',
      senderName: 'Priya Sharma',
      senderEmail: 'priya.sharma@example.com',
      senderZone: 'Velachery, Chennai',
      status: RequestStatus.accepted,
    ),
  ];

  String _search = '';
  RequestStatus? _filter;

  String _fmtDateTime(DateTime dt) {
    final d = DateFormat('EEE, MMM d').format(dt);
    final t = DateFormat('h:mm a').format(dt);
    return '$d • $t';
  }

  List<MeetingRequest> get _visible {
    return _requests.where((r) {
      final byFilter = _filter == null || r.status == _filter;
      final q = _search.trim().toLowerCase();
      final bySearch = q.isEmpty ||
          r.title.toLowerCase().contains(q) ||
          r.senderName.toLowerCase().contains(q) ||
          r.senderEmail.toLowerCase().contains(q) ||
          r.location.toLowerCase().contains(q);
      return byFilter && bySearch;
    }).toList();
  }

  void _setStatus(MeetingRequest r, RequestStatus s) {
    setState(() {
      r.status = s;
    });
    final msg = s == RequestStatus.accepted
        ? 'Request accepted'
        : s == RequestStatus.rejected
        ? 'Request rejected'
        : 'Request pending';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _viewDetails(MeetingRequest r) async {
    await showDialog<void>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) {
        return AlertDialog(
          title: Text(r.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          content: SizedBox(
            width: 320,
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: _Avatar(name: r.senderName, imageUrl: r.senderAvatarUrl),
                      title: Text(r.senderName),
                      subtitle: Text('${r.senderEmail} • ${r.senderZone}'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.event, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(_fmtDateTime(r.dateTime))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.place, size: 18),
                        const SizedBox(width: 6),
                        Expanded(child: Text(r.location)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (r.notes.isNotEmpty) ...[
                      Row(
                        children: const [
                          Icon(Icons.notes, size: 18),
                          SizedBox(width: 6),
                          Text('Notes', style: TextStyle(fontWeight: FontWeight.w600)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(r.notes),
                    ],
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('Status: ', style: TextStyle(fontWeight: FontWeight.w600)),
                        _StatusChip(status: r.status),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
            TextButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                _setStatus(r, RequestStatus.rejected);
              },
              icon: const Icon(Icons.close),
              label: const Text('Reject'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                _setStatus(r, RequestStatus.accepted);
              },
              icon: const Icon(Icons.check),
              label: const Text('Accept'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final counts = {
      RequestStatus.pending:
      _requests.where((r) => r.status == RequestStatus.pending).length,
      RequestStatus.accepted:
      _requests.where((r) => r.status == RequestStatus.accepted).length,
      RequestStatus.rejected:
      _requests.where((r) => r.status == RequestStatus.rejected).length,
    };

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text('Meeting Requests', style: TextStyle(color: Colors.black87)),
            // Slightly taller bottom to absorb text scale and small padding differences
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(104),
              child: _RequestsAppBarBottom(height: 104),
            ),
          ),

          SliverList.builder(
            itemCount: _visible.length,
            itemBuilder: (context, index) {
              final r = _visible[index];
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Card(
                  elevation: 1,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            _StatusChip(status: r.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.event, size: 16, color: Colors.black54),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _fmtDateTime(r.dateTime),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.place, size: 16, color: Colors.black54),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                r.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Avatar(name: r.senderName, imageUrl: r.senderAvatarUrl),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${r.senderName} • ${r.senderEmail} • ${r.senderZone}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: Colors.black54),
                              ),
                            ),
                          ],
                        ),
                        if (r.notes.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            r.notes,
                            style: const TextStyle(fontSize: 12, color: Colors.black54),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 8),
                        OverflowBar(
                          alignment: MainAxisAlignment.start,
                          spacing: 8,
                          overflowSpacing: 6,
                          children: [
                            TextButton.icon(
                              onPressed: () => _viewDetails(r),
                              icon: const Icon(Icons.visibility, size: 18),
                              label: const Text('View'),
                            ),
                            OutlinedButton.icon(
                              onPressed: r.status == RequestStatus.accepted
                                  ? null
                                  : () => _setStatus(r, RequestStatus.accepted),
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('Accept'),
                            ),
                            OutlinedButton.icon(
                              onPressed: r.status == RequestStatus.rejected
                                  ? null
                                  : () => _setStatus(r, RequestStatus.rejected),
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('Reject'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
    );
  }
}

// Strictly bounded bottom content for the SliverAppBar
class _RequestsAppBarBottom extends StatelessWidget {
  final double height;
  const _RequestsAppBarBottom({required this.height});

  @override
  Widget build(BuildContext context) {
    // If user has large text scaling, this extra height absorbs it without overflow
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, // do not exceed provided height
          children: [
            // Single-line dense search field
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 44),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by title, sender, email, or location',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (q) {
                  final state = context.findAncestorStateOfType<_RequestsPageState>();
                  state?.setState(() => state._search = q);
                },
              ),
            ),
            const SizedBox(height: 8),
            // Chips as a horizontal scroller with fixed height -> never wraps vertically
            SizedBox(
              height: 36,
              width: double.infinity,
              child: _ChipsRow(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_RequestsPageState>()!;
    final counts = {
      RequestStatus.pending:
      state._requests.where((r) => r.status == RequestStatus.pending).length,
      RequestStatus.accepted:
      state._requests.where((r) => r.status == RequestStatus.accepted).length,
      RequestStatus.rejected:
      state._requests.where((r) => r.status == RequestStatus.rejected).length,
    };
    return ListView(
      scrollDirection: Axis.horizontal,
      children: [
        _FilterChip(
          label: 'All',
          selected: state._filter == null,
          count: state._requests.length,
          onTap: () => state.setState(() => state._filter = null),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Pending',
          selected: state._filter == RequestStatus.pending,
          count: counts[RequestStatus.pending] ?? 0,
          onTap: () => state.setState(() => state._filter = RequestStatus.pending),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Accepted',
          selected: state._filter == RequestStatus.accepted,
          count: counts[RequestStatus.accepted] ?? 0,
          onTap: () => state.setState(() => state._filter = RequestStatus.accepted),
        ),
        const SizedBox(width: 8),
        _FilterChip(
          label: 'Rejected',
          selected: state._filter == RequestStatus.rejected,
          count: counts[RequestStatus.rejected] ?? 0,
          onTap: () => state.setState(() => state._filter = RequestStatus.rejected),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;
  final String imageUrl;
  const _Avatar({required this.name, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isNotEmpty) {
      return CircleAvatar(radius: 18, backgroundImage: NetworkImage(imageUrl));
    }
    final initials = _initials(name);
    return CircleAvatar(
      radius: 18,
      backgroundColor: const Color(0xFF42A5F5),
      child: Text(
        initials,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
  }
}

class _StatusChip extends StatelessWidget {
  final RequestStatus status;
  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;
    switch (status) {
      case RequestStatus.pending:
        bg = Colors.amber.shade100;
        fg = Colors.amber.shade900;
        label = 'Pending';
        break;
      case RequestStatus.accepted:
        bg = Colors.green.shade100;
        fg = Colors.green.shade900;
        label = 'Accepted';
        break;
      case RequestStatus.rejected:
        bg = Colors.red.shade100;
        fg = Colors.red.shade900;
        label = 'Rejected';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(label, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final int? count;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final text = count == null ? label : '$label (${count!})';
    return FilterChip(
      label: Text(text),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
      checkmarkColor: Theme.of(context).colorScheme.primary,
    );
  }
}