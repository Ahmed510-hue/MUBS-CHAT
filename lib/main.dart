import 'package:flutter/material.dart';
import 'screens/welcome.dart';
import 'screens/set_profile.dart';
import 'screens/chat.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'state/app_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final savedDark = prefs.getBool('darkMode') ?? false;
  darkModeNotifier.value = savedDark;
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: darkModeNotifier,
      builder: (context, isDark, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'MUBS Chat',
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.light,
            ),
            useMaterial3: true,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.deepPurple,
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
            brightness: Brightness.dark,
          ),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          initialRoute: '/',
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/':
                return MaterialPageRoute(
                  builder: (context) => const WelcomeScreen(),
                );
              case '/set_profile':
                return MaterialPageRoute(
                  builder: (context) => SetProfileScreen(),
                );
              case '/chat':
                return MaterialPageRoute(
                  builder: (context) => const ChatScreen(),
                  settings: settings,
                );
              default:
                return MaterialPageRoute(
                  builder: (context) => const WelcomeScreen(),
                );
            }
          },
        );
      },
    );
  }
}
