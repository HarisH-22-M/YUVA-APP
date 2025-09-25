import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Member {
  final String id;
  final String name;
  final String role;
  final String zone;
  final String email;
  final String avatarUrl;

  const Member({
    required this.id,
    required this.name,
    required this.role,
    required this.zone,
    required this.email,
    this.avatarUrl = '',
  });
}

class Community {
  final String id;
  final String name;
  final List<Member> members;

  const Community({
    required this.id,
    required this.name,
    required this.members,
  });
}

class MeetupPage extends StatefulWidget {
  const MeetupPage({super.key});

  @override
  State<MeetupPage> createState() => _MeetupPageState();
}

class _MeetupPageState extends State<MeetupPage> {
  final List<Community> _communities = [
    const Community(
      id: 'c1',
      name: 'OMR Commuters',
      members: [
        Member(
          id: '1',
          name: 'Aarav Kumar',
          role: 'Backend Engineer',
          zone: 'OMR, Chennai',
          email: 'aarav.kumar@example.com',
        ),
        Member(
          id: '2',
          name: 'Priya Sharma',
          role: 'Product Manager',
          zone: 'Velachery, Chennai',
          email: 'priya.sharma@example.com',
        ),
        Member(
          id: '3',
          name: 'Vikram Iyer',
          role: 'Mobile Dev',
          zone: 'Anna Nagar, Chennai',
          email: 'vikram.iyer@example.com',
        ),
      ],
    ),
    const Community(
      id: 'c2',
      name: 'City Center Riders',
      members: [
        Member(
          id: '4',
          name: 'Meera Nair',
          role: 'Data Scientist',
          zone: 'T Nagar, Chennai',
          email: 'meera.nair@example.com',
        ),
        Member(
          id: '5',
          name: 'Karthik Raj',
          role: 'DevOps',
          zone: 'Sholinganallur, Chennai',
          email: 'karthik.raj@example.com',
        ),
        Member(
          id: '6',
          name: 'Ananya Menon',
          role: 'UI/UX Designer',
          zone: 'Nungambakkam, Chennai',
          email: 'ananya.menon@example.com',
        ),
      ],
    ),
    const Community(
      id: 'c3',
      name: 'Early Birds',
      members: [
        Member(
          id: '7',
          name: 'Rahul Verma',
          role: 'QA Engineer',
          zone: 'Perungudi, Chennai',
          email: 'rahul.verma@example.com',
        ),
        Member(
          id: '8',
          name: 'Sneha Gupta',
          role: 'Scrum Master',
          zone: 'Adyar, Chennai',
          email: 'sneha.gupta@example.com',
        ),
      ],
    ),
  ];

  String? _selectedCommunityId;
  final Set<String> _selectedMemberIds = {};

  Community get _currentCommunity {
    final id = _selectedCommunityId ?? _communities.first.id;
    return _communities.firstWhere((c) => c.id == id);
  }

  List<Member> get _members => _currentCommunity.members;

  @override
  void initState() {
    super.initState();
    _selectedCommunityId = _communities.first.id;
  }

  void _toggleMember(String id, bool checked) {
    setState(() {
      if (checked) {
        _selectedMemberIds.add(id);
      } else {
        _selectedMemberIds.remove(id);
      }
    });
  }

  void _selectAllInCommunity(bool select) {
    setState(() {
      if (select) {
        _selectedMemberIds.addAll(_members.map((m) => m.id));
      } else {
        _selectedMemberIds.removeWhere(
              (id) => _members.any((m) => m.id == id),
        );
      }
    });
  }

  bool get _allSelectedForCurrent =>
      _members.isNotEmpty &&
          _members.every((m) => _selectedMemberIds.contains(m.id));

  Future<void> _openScheduleDialog() async {
    if (_selectedMemberIds.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one member')),
      );
      return;
    }

    final selectedMembers =
    _members.where((m) => _selectedMemberIds.contains(m.id)).toList();

    final titleCtrl = TextEditingController(text: 'Commuting Sync');
    final locationCtrl = TextEditingController(text: '');
    final notesCtrl = TextEditingController(text: '');

    DateTime? date = DateTime.now();
    TimeOfDay? time = const TimeOfDay(hour: 10, minute: 0);

    String fmtDate(DateTime? d) =>
        d == null ? 'Pick date' : DateFormat('EEE, MMM d, yyyy').format(d);
    String fmtTime(TimeOfDay? t) => t == null ? 'Pick time' : t.format(context);

    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return AlertDialog(
              title: const Text('Schedule Meeting'),
              content: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 460),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: titleCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Meeting Title',
                            prefixIcon: Icon(Icons.title),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showDatePicker(
                                    context: ctx,
                                    initialDate: date ?? DateTime.now(),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                  );
                                  if (picked != null) {
                                    setLocal(() => date = picked);
                                  }
                                },
                                icon: const Icon(Icons.event),
                                label: Text(fmtDate(date)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final picked = await showTimePicker(
                                    context: ctx,
                                    initialTime: time ?? TimeOfDay.now(),
                                  );
                                  if (picked != null) {
                                    setLocal(() => time = picked);
                                  }
                                },
                                icon: const Icon(Icons.schedule),
                                label: Text(fmtTime(time)),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: locationCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Location (optional)',
                            prefixIcon: Icon(Icons.place),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: notesCtrl,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Notes (optional)',
                            prefixIcon: Icon(Icons.notes),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Attendees (${selectedMembers.length}):',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 150),
                          child: ListView.builder(
                            shrinkWrap: true,
                            itemCount: selectedMembers.length,
                            itemBuilder: (_, i) {
                              final m = selectedMembers[i];
                              return ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: _Avatar(
                                    name: m.name, imageUrl: m.avatarUrl),
                                title: Text(m.name),
                                subtitle: Text('${m.email} • ${m.role}'),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (titleCtrl.text.trim().isEmpty ||
                        date == null ||
                        time == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Provide title, date, and time'),
                        ),
                      );
                      return;
                    }
                    Navigator.of(ctx).pop(true);
                  },
                  icon: const Icon(Icons.event_available),
                  label: const Text('Confirm'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meeting scheduled (demo)')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final allSelected = _allSelectedForCurrent;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Text(
              'Commuting Meetup',
              style: TextStyle(color: Colors.black87),
            ),
            centerTitle: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCommunityId,
                        decoration: InputDecoration(
                          labelText: 'Community',
                          prefixIcon: const Icon(Icons.groups_2),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          isDense: true,
                        ),
                        items: _communities
                            .map((c) => DropdownMenuItem<String>(
                          value: c.id,
                          child: Text(c.name),
                        ))
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          setState(() {
                            _selectedCommunityId = val;
                            _selectedMemberIds.removeWhere(
                                  (id) => !_members.any((m) => m.id == id),
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilterChip(
                      label:
                      Text(allSelected ? 'Unselect all' : 'Select all'),
                      selected: allSelected,
                      onSelected: (_) =>
                          _selectAllInCommunity(!allSelected),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Icon(Icons.directions_bus_filled, color: Colors.blue[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${_currentCommunity.name} • Members: ${_members.length} • Selected: ${_selectedMemberIds.where((id) => _members.any((m) => m.id == id)).length}',
                    style:
                    const TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          SliverList.builder(
            itemCount: _members.length,
            itemBuilder: (context, index) {
              final m = _members[index];
              final checked = _selectedMemberIds.contains(m.id);
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Card(
                  elevation: 1,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    onTap: () => _toggleMember(m.id, !checked),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _Avatar(name: m.name, imageUrl: m.avatarUrl),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.name,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    )),
                                const SizedBox(height: 4),
                                Text(
                                  m.role,
                                  style: const TextStyle(fontSize: 13, color: Colors.black87),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.place, size: 16, color: Colors.black45),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        m.zone,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(Icons.email, size: 16, color: Colors.black45),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        m.email,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Checkbox(
                            value: checked,
                            onChanged: (v) => _toggleMember(m.id, v ?? false),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 88)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            height: 56,
            child: FilledButton.icon(
              onPressed: _openScheduleDialog,
              icon: const Icon(Icons.event_note),
              label: const Text('Schedule Meeting'),
              style: FilledButton.styleFrom(
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ),
      ),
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
      return const CircleAvatar(radius: 26, backgroundImage: NetworkImage('')); // Replace with real URL if used
    }
    final initials = _initials(name);
    return CircleAvatar(
      radius: 26,
      backgroundColor: const Color(0xFF42A5F5),
      child: Text(
        initials,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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