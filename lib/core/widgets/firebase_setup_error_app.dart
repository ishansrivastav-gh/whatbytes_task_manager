import 'package:flutter/material.dart';

/// Shown instead of the app when Firebase has not been configured yet, so the
/// developer gets a clear hint rather than a blank screen.
class FirebaseSetupErrorApp extends StatelessWidget {
  const FirebaseSetupErrorApp({super.key, required this.error});

  final String error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.settings_suggest_rounded, size: 48),
                const SizedBox(height: 16),
                const Text(
                  'Firebase setup needed',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Run `flutterfire configure` in the project folder, then '
                  'restart the app. Full steps are in SETUP_INSTRUCTIONS.md.',
                ),
                const SizedBox(height: 16),
                Text(error, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
