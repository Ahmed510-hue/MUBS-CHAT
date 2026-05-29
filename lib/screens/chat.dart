import 'package:flutter/material.dart';
import 'contacts_list.dart';
import 'friend_suggestions.dart';
import 'ai_assistant.dart';
import 'settings_screen.dart';
import '../widgets/app_drawer.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedIndex = 0;
  bool _initialized = false;

  final List<Widget> _screens = [
    const ContactsListScreen(),
    const FriendSuggestionsScreen(),
    const AIAssistantScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<dynamic, dynamic>?;
      if (args != null && args['initialIndex'] is int) {
        final idx = args['initialIndex'] as int;
        if (idx >= 0 && idx < _screens.length) {
          _selectedIndex = idx;
        }
      }
      _initialized = true;
    }
    return Scaffold(
      drawer: const AppDrawer(),
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Suggest',
          ),
          BottomNavigationBarItem(
            icon: Stack(
              children: [
                Icon(Icons.smart_toy_outlined),
                Positioned(
                  right: 0,
                  top: 0,
                  child: CircleAvatar(
                    radius: 6,
                    backgroundColor: Colors.blue,
                    child: Text(
                      'AI',
                      style: TextStyle(fontSize: 6, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            label: 'Assistant',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
