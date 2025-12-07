import 'package:flutter/material.dart';
import '../widgets/app_drawer.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({Key? key}) : super(key: key);

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _autoNavigate = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<dynamic, dynamic>?;
      if (args != null && args['auto'] == false) {
        _autoNavigate = false;
      }

      if (_autoNavigate) {
        // wait a few seconds to simulate loading then go to set_profile
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) Navigator.pushReplacementNamed(context, '/set_profile');
        });
      }

      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo
                Image.asset(
                  'assets/images/mubs_logo.png',
                  width: 140,
                  height: 140,
                  fit: BoxFit.contain,
                  errorBuilder: (c, e, s) => const CircleAvatar(
                    radius: 56,
                    child: Icon(Icons.school, size: 56),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Welcome to MUBS Chat',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                if (_autoNavigate)
                  Column(
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Loading...'),
                    ],
                  )
                else
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                          context,
                          '/set_profile',
                        ),
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
