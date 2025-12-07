import 'package:flutter/material.dart';
import 'conversation_screen.dart';
import '../widgets/app_drawer.dart';

class Contact {
  final String name;
  final String subtitle;
  final String? avatarText;
  final IconData? groupIcon;
  final bool isGroup;

  Contact({
    required this.name,
    required this.subtitle,
    this.avatarText,
    this.groupIcon,
    this.isGroup = false,
  });
}

class ContactsListScreen extends StatefulWidget {
  const ContactsListScreen({super.key});

  @override
  State<ContactsListScreen> createState() => _ContactsListScreenState();
}

class _ContactsListScreenState extends State<ContactsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  List<Contact> _filteredContacts = [];

  final List<Contact> _allContacts = [
    Contact(
      name: 'John Mugisha',
      subtitle: 'BBC Y3S1 - Study group tomorrow?',
      avatarText: 'JM',
    ),
    Contact(
      name: 'Alice Nambi',
      subtitle: 'BCom Y3S1 - Thanks for the notes!',
      avatarText: 'AS',
    ),
    Contact(
      name: 'BBC Year 3 Study Group',
      subtitle: '15 members',
      groupIcon: Icons.menu_book,
      isGroup: true,
    ),
    Contact(
      name: 'Bob Katende',
      subtitle: 'BBC Y3S1 - See you in class',
      avatarText: 'BK',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _filteredContacts = _allContacts;
    _searchController.addListener(_filterContacts);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _filterContacts() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        _filteredContacts = _allContacts;
      } else {
        _filteredContacts = _allContacts
            .where(
              (contact) =>
                  contact.name.toLowerCase().contains(query) ||
                  contact.subtitle.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Chats',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () async {
              await showSearch(
                context: context,
                delegate: ContactsSearchDelegate(_allContacts),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              decoration: InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredContacts.length,
              itemBuilder: (context, index) {
                final contact = _filteredContacts[index];
                return _buildContactTile(contact);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Colors.green,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildContactTile(Contact contact) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          ListTile(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ConversationScreen(
                    contactName: contact.name,
                    contactSubtitle: contact.subtitle.split(' - ')[0],
                    isGroup: contact.isGroup,
                  ),
                ),
              );
            },
            leading: CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFF6C63FF),
              child: contact.groupIcon != null
                  ? Icon(contact.groupIcon, color: Colors.white, size: 28)
                  : Text(
                      contact.avatarText ?? '',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
            ),
            title: Text(
              contact.name,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
            subtitle: Text(
              contact.subtitle,
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Divider(height: 1, color: Colors.grey[300]),
        ],
      ),
    );
  }
}

class ContactsSearchDelegate extends SearchDelegate<Contact?> {
  final List<Contact> contacts;

  ContactsSearchDelegate(this.contacts);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = contacts
        .where(
          (c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.subtitle.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final contact = results[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF6C63FF),
            child: contact.groupIcon != null
                ? Icon(contact.groupIcon, color: Colors.white)
                : Text(contact.avatarText ?? ''),
          ),
          title: Text(contact.name),
          subtitle: Text(contact.subtitle),
          onTap: () {
            close(context, contact);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ConversationScreen(
                  contactName: contact.name,
                  contactSubtitle: contact.subtitle.split(' - ')[0],
                  isGroup: contact.isGroup,
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final suggestions = contacts
        .where(
          (c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.subtitle.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();

    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final contact = suggestions[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: const Color(0xFF6C63FF),
            child: contact.groupIcon != null
                ? Icon(contact.groupIcon, color: Colors.white)
                : Text(contact.avatarText ?? ''),
          ),
          title: Text(contact.name),
          subtitle: Text(contact.subtitle),
          onTap: () {
            close(context, contact);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ConversationScreen(
                  contactName: contact.name,
                  contactSubtitle: contact.subtitle.split(' - ')[0],
                  isGroup: contact.isGroup,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
