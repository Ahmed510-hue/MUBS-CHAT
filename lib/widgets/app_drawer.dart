import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
// Use named routes to avoid circular imports with screens

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _name = 'User';
  String _email = '';
  String _contact = '';
  String _description = '';
  Uint8List? _webImage;
  String? _imagePath;
  bool _notifications = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('name') ?? 'User';
      _email = prefs.getString('email') ?? '';
      _contact = prefs.getString('contact') ?? '';
      _description = prefs.getString('description') ?? '';
      _notifications = prefs.getBool('notifications') ?? true;
      _darkMode = prefs.getBool('darkMode') ?? false;
      if (kIsWeb) {
        final b64 = prefs.getString('imageBytes');
        if (b64 != null && b64.isNotEmpty) {
          try {
            _webImage = base64Decode(b64);
          } catch (_) {
            _webImage = null;
          }
        }
        _imagePath = null;
      } else {
        _imagePath = prefs.getString('imagePath');
        _webImage = null;
      }
    });
  }

  Future<void> _setNotifications(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', v);
    setState(() => _notifications = v);
    // Show a quick message when notifications are toggled from the drawer
    final message = v ? 'Notifications enabled' : 'Notifications disabled';
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _setDarkMode(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', v);
    setState(() => _darkMode = v);
    // Notify global app state so the theme updates immediately
    try {
      darkModeNotifier.value = v;
    } catch (_) {}
  }

  void _navigateToRoute(
    String routeName, {
    bool replace = false,
    Map<String, dynamic>? arguments,
  }) {
    Navigator.pop(context);
    if (replace) {
      Navigator.pushReplacementNamed(context, routeName, arguments: arguments);
    } else {
      Navigator.pushNamed(context, routeName, arguments: arguments);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider? avatarImage = kIsWeb
        ? (_webImage != null ? MemoryImage(_webImage!) : null)
        : (_imagePath != null && File(_imagePath!).existsSync()
              ? FileImage(File(_imagePath!))
              : null);

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF075E54)),
              accountName: Text(_name),
              accountEmail: Text(_email),
              currentAccountPicture: CircleAvatar(
                backgroundColor: const Color(0xFF6C63FF),
                backgroundImage: avatarImage,
                child: avatarImage == null
                    ? Text(
                        _name.isNotEmpty ? _name[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          fontSize: 28,
                          color: Colors.white,
                        ),
                      )
                    : null,
              ),
            ),
            if (_contact.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.contact_phone),
                title: const Text('Contact'),
                subtitle: Text(_contact),
              ),
            if (_description.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: const Text('About'),
                subtitle: Text(
                  _description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.chat_bubble_outline),
              title: const Text('Chats'),
              onTap: () => _navigateToRoute(
                '/chat',
                replace: true,
                arguments: {'initialIndex': 0},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: const Text('Friend Suggestions'),
              onTap: () => _navigateToRoute(
                '/chat',
                replace: true,
                arguments: {'initialIndex': 1},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.smart_toy_outlined),
              title: const Text('AI Assistant'),
              onTap: () => _navigateToRoute(
                '/chat',
                replace: true,
                arguments: {'initialIndex': 2},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person),
              title: const Text('Edit Profile'),
              onTap: () => _navigateToRoute('/set_profile'),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => _navigateToRoute('/chat', replace: true),
            ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Notifications'),
              value: _notifications,
              onChanged: (v) => _setNotifications(v),
            ),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Dark Mode'),
              value: _darkMode,
              onChanged: (v) => _setDarkMode(v),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                await AuthService().signOut();
                if (mounted) {
                  // ignore: use_build_context_synchronously
                  Navigator.pushReplacementNamed(context, '/set_profile');
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
