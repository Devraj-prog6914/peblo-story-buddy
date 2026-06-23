import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../../models/story.dart';
import '../providers/quiz_provider.dart';

class QuizScreen extends ConsumerStatefulWidget {
  final StoryModel story;

  const QuizScreen({super.key, required this.story});

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late ConfettiController _confettiController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(quizProvider.notifier).initQuiz(widget.story);
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);
    final notifier = ref.read(quizProvider.notifier);
    final quizzes = widget.story.quizzes;

    if (quizzes == null || quizzes.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text("Quiz")),
        body: const Center(child: Text("No quiz available for this story.")),
      );
    }

    final finalScore = quizzes.length - quizState.failedQuestions.length;

    if (quizState.isFinished) {
      return Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  "assets/images/dancing_kid.gif",
                  height: 200,
                  width: 200,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(Icons.emoji_events, size: 120, color: Colors.amber),
                ),
              ).animate().scale(duration: 500.ms, curve: Curves.easeOutBack),
              const SizedBox(height: 24),
              const Text(
                "Quiz Completed!",
                style: TextStyle(
                  fontSize: 36,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Nunito',
                ),
              ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2, end: 0),
              const SizedBox(height: 16),
              Text(
                "You scored $finalScore out of ${quizzes.length}!",
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontFamily: 'Nunito',
                ),
              ).animate().fadeIn(delay: 600.ms).scale(),
              const SizedBox(height: 40),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  "Back to Library",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      );
    }

    final quiz = quizzes[quizState.currentQuestionIndex];

    ref.listen<QuizState>(quizProvider, (previous, next) {
      if (!previous!.hasAnswered && next.hasAnswered) {
        if (next.isCorrect) {
          HapticFeedback.heavyImpact();
          _confettiController.play();
        } else {
          HapticFeedback.vibrate();
        }
      }
      
      if (!previous.isFinished && next.isFinished) {
        // Trigger massive confetti
        _confettiController.play();
        
        // Play local kids cheering sound
        _audioPlayer.play(AssetSource('audio/kids_cheering.mp3'));
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          "Question ${quizState.currentQuestionIndex + 1} of ${quizzes.length}",
          style: const TextStyle(color: Colors.black54, fontSize: 16, fontFamily: 'Nunito'),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  Text(
                    quiz.question,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                      fontFamily: 'Nunito',
                    ),
                    textAlign: TextAlign.center,
                  ).animate(key: ValueKey(quizState.currentQuestionIndex)).fadeIn(duration: 400.ms).slideY(begin: 0.2, end: 0),
                  
                  const SizedBox(height: 40),
                  
                  ...quiz.options.map((option) {
                    final isSelected = quizState.selectedAnswer == option;
                    final isCorrectAnswer = option == quiz.answer;
                    
                    Color bgColor = Colors.white;
                    Color borderColor = Colors.grey[300]!;
                    Color textColor = Colors.black87;
                    
                    if (quizState.hasAnswered) {
                      if (isCorrectAnswer) {
                        bgColor = const Color(0xFFE8F5E9);
                        borderColor = const Color(0xFF4CAF50);
                        textColor = const Color(0xFF2E7D32);
                      } else if (isSelected && !quizState.isCorrect) {
                        bgColor = const Color(0xFFFFEBEE);
                        borderColor = const Color(0xFFF44336);
                        textColor = const Color(0xFFC62828);
                      }
                    }

                    Widget optionWidget = GestureDetector(
                      onTapDown: (_) => HapticFeedback.lightImpact(),
                      onTap: () {
                        if (!quizState.hasAnswered) {
                          _audioPlayer.play(UrlSource('https://www.myinstants.com/media/sounds/pop.mp3'));
                        }
                        notifier.submitAnswer(option);
                      },
                      child: TweenAnimationBuilder(
                        duration: const Duration(milliseconds: 150),
                        tween: Tween<double>(begin: 1.0, end: (quizState.hasAnswered && isSelected) ? 0.95 : 1.0),
                        builder: (context, double scale, child) {
                          return Transform.scale(
                            scale: scale,
                            child: child,
                          );
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: textColor,
                              fontFamily: 'Nunito',
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );

                    if (quizState.hasAnswered && isSelected && !quizState.isCorrect) {
                      optionWidget = optionWidget.animate(onPlay: (controller) => controller.repeat(count: 1))
                          .shake(hz: 8, duration: 400.ms, curve: Curves.easeInOutCubic);
                    } else if (quizState.hasAnswered && isCorrectAnswer) {
                      optionWidget = optionWidget.animate()
                          .scale(begin: const Offset(1, 1), end: const Offset(1.05, 1.05), duration: 200.ms)
                          .then()
                          .scale(begin: const Offset(1.05, 1.05), end: const Offset(1, 1), duration: 200.ms);
                    } else if (!quizState.hasAnswered) {
                      optionWidget = optionWidget.animate(key: ValueKey("${quizState.currentQuestionIndex}_$option")).fadeIn(delay: 200.ms).slideX(begin: 0.1, end: 0);
                    }

                    return optionWidget;
                  }),

                  const Spacer(),
                  
                  if (quizState.hasAnswered)
                    Column(
                      children: [
                        Text(
                          quizState.isCorrect ? "Awesome job! ⭐" : "Oops! Keep trying! 💫",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: quizState.isCorrect ? Colors.green : Colors.red,
                            fontFamily: 'Nunito',
                          ),
                        ).animate(key: ValueKey("feedback_${quizState.currentQuestionIndex}")).fadeIn().scale(),
                        const SizedBox(height: 24),
                        if (quizState.isCorrect)
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            onPressed: () => notifier.nextQuestion(),
                            child: Text(
                              quizState.currentQuestionIndex == quizzes.length - 1 ? "Finish Quiz" : "Next Question",
                              style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold),
                            ),
                          ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0)
                        else
                          TextButton(
                            onPressed: () => notifier.resetQuiz(),
                            child: const Text(
                              "Try Again",
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                          ).animate().fadeIn(delay: 500.ms),
                      ],
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }
}
