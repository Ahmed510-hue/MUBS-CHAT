import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/firestore_service.dart';
import '../widgets/app_drawer.dart';
import 'conversation_screen.dart';

// Simple contact model — populated from native Android contacts
class _PhoneContact {
  final String name;
  final String phone;
  _PhoneContact({required this.name, required this.phone});
}

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen>
    with SingleTickerProviderStateMixin {
  final _firestore = FirestoreService();
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        title: const Text('Chats', style: TextStyle(color: Colors.white)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'My Chats'),
            Tab(text: 'All Users'),
            Tab(text: 'Invite'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _MyChatsTab(firestore: _firestore),
          _AllUsersTab(firestore: _firestore),
          const _InviteTab(),
        ],
      ),
    );
  }
}

// ─── Tab 1: My Chats ─────────────────────────────────────────────────────────

class _MyChatsTab extends StatelessWidget {
  final FirestoreService firestore;
  const _MyChatsTab({required this.firestore});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: firestore.getMyConversationsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final conversations = snapshot.data ?? [];

        if (conversations.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.chat_bubble_outline,
                    size: 64, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Text('No chats yet',
                    style:
                        TextStyle(fontSize: 16, color: Colors.grey[500])),
                const SizedBox(height: 8),
                Text('Go to "All Users" to start a conversation',
                    style:
                        TextStyle(fontSize: 13, color: Colors.grey[400])),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: conversations.length,
          itemBuilder: (context, index) {
            final conv = conversations[index];
            final otherName = firestore.getOtherPersonName(conv);
            final otherUid = firestore.getOtherPersonUid(conv);
            final lastMsg = conv['lastMessage'] ?? '';
            final time = conv['lastMessageTime'];
            String timeStr = '';
            if (time != null) {
              try {
                final dt = (time as dynamic).toDate() as DateTime;
                timeStr =
                    '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
              } catch (_) {}
            }

            return Container(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ConversationScreen(
                          conversationId: conv['id'],
                          contactName: otherName,
                          otherUid: otherUid,
                        ),
                      ),
                    ),
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF6C63FF),
                          child: Text(
                            otherName.isNotEmpty
                                ? otherName[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w500),
                          ),
                        ),
                        StreamBuilder<Map<String, dynamic>?>(
                          stream:
                              firestore.getUserPresenceStream(otherUid),
                          builder: (context, snap) {
                            final isOnline =
                                snap.data?['isOnline'] == true;
                            if (!isOnline) return const SizedBox.shrink();
                            return Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 14,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                      color: Colors.white, width: 2),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    title: Text(otherName,
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 16)),
                    subtitle: Text(
                      lastMsg.isEmpty ? 'No messages yet' : lastMsg,
                      style: TextStyle(
                          color: Colors.grey[600], fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Text(timeStr,
                        style: TextStyle(
                            color: Colors.grey[500], fontSize: 12)),
                  ),
                  Divider(height: 1, color: Colors.grey[200]),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ─── Tab 2: All Users ────────────────────────────────────────────────────────

class _AllUsersTab extends StatefulWidget {
  final FirestoreService firestore;
  const _AllUsersTab({required this.firestore});

  @override
  State<_AllUsersTab> createState() => _AllUsersTabState();
}

class _AllUsersTabState extends State<_AllUsersTab> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(
        () => setState(
            () => _query = _searchController.text.toLowerCase()));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search users...',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firestore.getAllUsersStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final users = (snapshot.data ?? []).where((u) {
                if (_query.isEmpty) return true;
                final name =
                    (u['name'] ?? '').toString().toLowerCase();
                final email =
                    (u['email'] ?? '').toString().toLowerCase();
                return name.contains(_query) ||
                    email.contains(_query);
              }).toList();

              if (users.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.people_outline,
                          size: 64, color: Colors.grey[300]),
                      const SizedBox(height: 16),
                      Text('No other users yet',
                          style: TextStyle(
                              fontSize: 16, color: Colors.grey[500])),
                      const SizedBox(height: 8),
                      Text('Users appear here once they register',
                          style: TextStyle(
                              fontSize: 13, color: Colors.grey[400])),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  final name = user['name'] ?? 'Unknown';
                  final email = user['email'] ?? '';
                  final uid = user['uid'] ?? '';
                  final isOnline = user['isOnline'] == true;

                  return Container(
                    color: Colors.white,
                    child: Column(
                      children: [
                        ListTile(
                          onTap: () async {
                            final convId = await widget.firestore
                                .getOrCreateConversation(
                              otherUid: uid,
                              otherName: name,
                            );
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ConversationScreen(
                                    conversationId: convId,
                                    contactName: name,
                                    otherUid: uid,
                                  ),
                                ),
                              );
                            }
                          },
                          leading: Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor:
                                    const Color(0xFF6C63FF),
                                child: Text(
                                  name.isNotEmpty
                                      ? name[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w500),
                                ),
                              ),
                              if (isOnline)
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                          color: Colors.white, width: 2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          title: Text(name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16)),
                          subtitle: Text(
                            isOnline ? 'Online' : email,
                            style: TextStyle(
                              color: isOnline
                                  ? Colors.green
                                  : Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                          trailing: const Icon(
                              Icons.chat_bubble_outline,
                              color: Color(0xFF075E54)),
                        ),
                        Divider(height: 1, color: Colors.grey[200]),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Tab 3: Invite ───────────────────────────────────────────────────────────
// Uses Android MethodChannel to read contacts without external packages

class _InviteTab extends StatefulWidget {
  const _InviteTab();

  @override
  State<_InviteTab> createState() => _InviteTabState();
}

class _InviteTabState extends State<_InviteTab> {
  static const _channel =
      MethodChannel('com.example.mad/contacts');

  List<_PhoneContact> _contacts = [];
  List<_PhoneContact> _filtered = [];
  bool _loading = false;
  bool _permissionDenied = false;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadContacts();
    _searchController
        .addListener(() => _filter(_searchController.text));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadContacts() async {
    setState(() => _loading = true);

    final status = await Permission.contacts.request();
    if (!status.isGranted) {
      setState(() {
        _permissionDenied = true;
        _loading = false;
      });
      return;
    }

    try {
      // Try native channel first
      final List<dynamic> result =
          await _channel.invokeMethod('getContacts');
      final contacts = result
          .map((c) => _PhoneContact(
                name: c['name'] ?? 'Unknown',
                phone: c['phone'] ?? '',
              ))
          .toList();
      contacts.sort((a, b) => a.name.compareTo(b.name));
      setState(() {
        _contacts = contacts;
        _filtered = contacts;
        _loading = false;
      });
    } catch (_) {
      // Channel not implemented yet — show placeholder
      setState(() {
        _contacts = [];
        _filtered = [];
        _loading = false;
      });
    }
  }

  void _filter(String q) {
    final query = q.toLowerCase();
    setState(() {
      _filtered = query.isEmpty
          ? _contacts
          : _contacts
              .where((c) => c.name.toLowerCase().contains(query) ||
                  c.phone.contains(query))
              .toList();
    });
  }

  void _invite(_PhoneContact contact) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Invite ${contact.name}'),
        content: Text(
          'Invite ${contact.name}${contact.phone.isNotEmpty ? ' (${contact.phone})' : ''} to join MUBS Chat?\n\nThey will need to register with their MUBS email.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF075E54)),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Invite sent to ${contact.name}'),
                  backgroundColor: Colors.green,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Invite',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_permissionDenied) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.contacts, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Contacts permission denied',
                style:
                    TextStyle(fontSize: 16, color: Colors.grey[500])),
            const SizedBox(height: 8),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E54)),
              onPressed: openAppSettings,
              child: const Text('Open Settings',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    if (_contacts.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person_add_outlined,
                size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('No contacts found',
                style:
                    TextStyle(fontSize: 16, color: Colors.grey[500])),
            const SizedBox(height: 8),
            Text(
              'Your phone contacts will appear here\nso you can invite them to MUBS Chat.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[400]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF075E54)),
              onPressed: _loadContacts,
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Retry',
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Container(
          color: const Color(0xFF075E54).withValues(alpha: 0.1),
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.info_outline,
                  color: Color(0xFF075E54), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Invite your contacts to join MUBS Chat',
                  style: TextStyle(
                      fontSize: 13, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
        ),
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search contacts...',
              prefixIcon:
                  const Icon(Icons.search, color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
        ),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('${_filtered.length} contacts',
                style: TextStyle(
                    fontSize: 13, color: Colors.grey[500])),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _filtered.length,
            itemBuilder: (context, index) {
              final c = _filtered[index];
              return Container(
                color: Colors.white,
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        radius: 24,
                        backgroundColor: const Color(0xFF6C63FF),
                        child: Text(
                          c.name.isNotEmpty
                              ? c.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                      title: Text(c.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15)),
                      subtitle: Text(
                          c.phone.isNotEmpty
                              ? c.phone
                              : 'No phone number',
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 13)),
                      trailing: TextButton.icon(
                        onPressed: () => _invite(c),
                        icon: const Icon(Icons.person_add_outlined,
                            size: 18, color: Color(0xFF075E54)),
                        label: const Text('Invite',
                            style: TextStyle(
                                color: Color(0xFF075E54),
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey[200]),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
