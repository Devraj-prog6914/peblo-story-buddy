import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/splash/screens/splash_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: StoryBuddyApp(),
    ),
  );
}

class StoryBuddyApp extends StatelessWidget {
  const StoryBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peblo Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF1B1B3A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          surface: const Color(0xFF1B1B3A),
          primary: const Color(0xFF6C63FF),
          secondary: const Color(0xFFFF6584),
          tertiary: const Color(0xFF43E97B),
          brightness: Brightness.dark,
        ),
        fontFamily: 'Nunito',
        useMaterial3: true,
      ),
      home: const SplashScreen(),
    );
  }
}
