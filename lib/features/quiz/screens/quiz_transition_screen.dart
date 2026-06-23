import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/story.dart';
import 'quiz_screen.dart';

class QuizTransitionScreen extends StatelessWidget {
  final StoryModel story;

  const QuizTransitionScreen({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    Future.delayed(const Duration(seconds: 3), () {
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuizScreen(story: story),
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primary,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.celebration,
              size: 100,
              color: Colors.white,
            )
            .animate(onPlay: (controller) => controller.repeat())
            .shimmer(duration: 1200.ms, color: Colors.yellow)
            .scale(begin: const Offset(0.8, 0.8), end: const Offset(1.2, 1.2), duration: 1000.ms, curve: Curves.easeInOut)
            .then()
            .scale(begin: const Offset(1.2, 1.2), end: const Offset(0.8, 0.8), duration: 1000.ms, curve: Curves.easeInOut),
            
            const SizedBox(height: 40),
            
            const Text(
              "Story complete! 🎉",
              style: TextStyle(
                fontSize: 32,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Nunito',
              ),
            ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.5, end: 0),
            
            const SizedBox(height: 20),
            
            const Text(
              "Ready for a fun quiz?",
              style: TextStyle(
                fontSize: 24,
                color: Colors.white70,
                fontFamily: 'Nunito',
              ),
            ).animate(delay: 800.ms).fadeIn(duration: 600.ms),
          ],
        ),
      ),
    );
  }
}
