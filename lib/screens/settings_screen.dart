import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _authService = AuthService();
  final _imagePicker = ImagePicker();
  String _userName = '';
  String? _imagePath;
  Uint8List? _webImage;
  String _userContact = '';
  String _userDescription = '';
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  // Track which sections are expanded
  bool _accountExpanded = false;
  bool _preferencesExpanded = false;
  bool _supportExpanded = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _userName = prefs.getString('name') ?? 'User';
        _userContact = prefs.getString('contact') ?? '';
        _userDescription = prefs.getString('description') ?? '';
        if (kIsWeb) {
          final String? b64 = prefs.getString('imageBytes');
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
        _notificationsEnabled = prefs.getBool('notifications') ?? true;
        _darkModeEnabled = prefs.getBool('darkMode') ?? false;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', value);
    // Show a simple message when notifications are toggled
    final message = value ? 'Notifications enabled' : 'Notifications disabled';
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

  Future<void> _toggleDarkMode(bool value) async {
    setState(() => _darkModeEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
    darkModeNotifier.value = value;
  }

  Future<void> _pickProfilePicture() async {
    try {
      final picked = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked == null) return;

      final prefs = await SharedPreferences.getInstance();

      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        await prefs.setString('imageBytes', base64Encode(bytes));
        setState(() => _webImage = bytes);
      } else {
        final appDir = await getApplicationDocumentsDirectory();
        final fileName =
            'profile_${DateTime.now().millisecondsSinceEpoch}${p.extension(picked.path)}';
        final savedPath = p.join(appDir.path, fileName);
        await File(picked.path).copy(savedPath);
        await prefs.setString('imagePath', savedPath);
        setState(() => _imagePath = savedPath);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile picture updated'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? Colors.grey[850]! : Colors.white;
    final bgColor = isDark ? Colors.grey[900]! : Colors.grey[100]!;
    final textColor = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: const Color(0xFF075E54),
        leading: Navigator.of(context).canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        title: const Text(
          'Settings',
          style: TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
      body: ListView(
        children: [
          // Profile Header
          Container(
            color: cardColor,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Builder(
                  builder: (context) {
                    final ImageProvider? avatarImage = kIsWeb
                        ? (_webImage != null ? MemoryImage(_webImage!) : null)
                        : (_imagePath != null && File(_imagePath!).existsSync()
                              ? FileImage(File(_imagePath!))
                              : null);

                    return GestureDetector(
                      onTap: _pickProfilePicture,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 35,
                            backgroundColor: const Color(0xFF6C63FF),
                            backgroundImage: avatarImage,
                            child: avatarImage == null
                                ? Text(
                                    _userName.isNotEmpty
                                        ? _userName[0].toUpperCase()
                                        : 'U',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFF075E54),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt,
                                  color: Colors.white, size: 14),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      if (_userContact.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          _userContact,
                          style: TextStyle(
                              fontSize: 13,
                              color: textColor.withValues(alpha: 0.7)),
                        ),
                      ],
                      if (_userDescription.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          _userDescription,
                          style: TextStyle(
                              fontSize: 13,
                              color: textColor.withValues(alpha: 0.6)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, color: Color(0xFF075E54)),
                  onPressed: () => Navigator.pushNamed(context, '/set_profile'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Account Section (Expandable)
          _buildExpandableSection(
            title: 'Account',
            icon: Icons.person,
            isExpanded: _accountExpanded,
            onTap: () => setState(() => _accountExpanded = !_accountExpanded),
            children: [
              _buildSettingsTile(
                icon: Icons.person_outline,
                title: 'Edit Profile',
                onTap: () => Navigator.pushNamed(context, '/set_profile'),
              ),
              _buildSettingsTile(
                icon: Icons.lock_outline,
                title: 'Privacy',
                onTap: () {},
              ),
              _buildSettingsTile(
                icon: Icons.security_outlined,
                title: 'Security',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Preferences Section (Expandable)
          _buildExpandableSection(
            title: 'Preferences',
            icon: Icons.settings,
            isExpanded: _preferencesExpanded,
            onTap: () =>
                setState(() => _preferencesExpanded = !_preferencesExpanded),
            children: [
              _buildSwitchTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                subtitle: 'Receive chat and friend notifications',
                value: _notificationsEnabled,
                onChanged: _toggleNotifications,
              ),
              _buildSwitchTile(
                icon: Icons.dark_mode_outlined,
                title: 'Dark Mode',
                subtitle: 'Enable dark theme',
                value: _darkModeEnabled,
                onChanged: _toggleDarkMode,
              ),
              _buildSettingsTile(
                icon: Icons.language_outlined,
                title: 'Language',
                subtitle: 'English',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Support Section (Expandable)
          _buildExpandableSection(
            title: 'Support & About',
            icon: Icons.help,
            isExpanded: _supportExpanded,
            onTap: () => setState(() => _supportExpanded = !_supportExpanded),
            children: [
              _buildSettingsTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {},
              ),
              _buildSettingsTile(
                icon: Icons.info_outline,
                title: 'About',
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'MUBS Chat',
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(
                      Icons.chat,
                      size: 48,
                      color: Color(0xFF075E54),
                    ),
                    children: const [
                      Text(
                        'A chat application for MUBS students to connect and collaborate.',
                      ),
                    ],
                  );
                },
              ),
              _buildSettingsTile(
                icon: Icons.policy_outlined,
                title: 'Privacy Policy',
                onTap: () {},
              ),
              _buildSettingsTile(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Logout Button (Not expandable)
          Container(
            color: cardColor,
            child: _buildSettingsTile(
              icon: Icons.logout,
              title: 'Logout',
              textColor: Colors.red,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () async {
                          Navigator.pop(context); // close dialog first
                          await _authService.signOut();
                          if (mounted) {
                            Navigator.pushReplacementNamed(context, '/set_profile');
                          }
                        },
                        child: const Text(
                          'Logout',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildExpandableSection({
    required String title,
    required IconData icon,
    required bool isExpanded,
    required VoidCallback onTap,
    required List<Widget> children,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? Colors.grey[850]! : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF075E54).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: const Color(0xFF075E54), size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Column(
              children: [const Divider(height: 1), ...children],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? textColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? const Color(0xFF075E54)),
      title: Text(title, style: TextStyle(fontSize: 15, color: textColor)),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      secondary: Icon(icon, color: const Color(0xFF075E54)),
      title: Text(title, style: const TextStyle(fontSize: 15)),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(fontSize: 13, color: Colors.grey[600]),
            )
          : null,
      value: value,
      activeThumbColor: Colors.green,
      onChanged: onChanged,
    );
  }
}
