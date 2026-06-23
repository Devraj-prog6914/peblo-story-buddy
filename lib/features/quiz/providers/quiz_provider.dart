import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/story.dart';

class QuizState {
  final bool hasAnswered;
  final bool isCorrect;
  final String? selectedAnswer;
  final int currentQuestionIndex;
  final bool isFinished;
  final Set<int> failedQuestions;

  QuizState({
    this.hasAnswered = false,
    this.isCorrect = false,
    this.selectedAnswer,
    this.currentQuestionIndex = 0,
    this.isFinished = false,
    this.failedQuestions = const {},
  });

  QuizState copyWith({
    bool? hasAnswered,
    bool? isCorrect,
    String? selectedAnswer,
    int? currentQuestionIndex,
    bool? isFinished,
    Set<int>? failedQuestions,
  }) {
    return QuizState(
      hasAnswered: hasAnswered ?? this.hasAnswered,
      isCorrect: isCorrect ?? this.isCorrect,
      selectedAnswer: selectedAnswer ?? this.selectedAnswer,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      isFinished: isFinished ?? this.isFinished,
      failedQuestions: failedQuestions ?? this.failedQuestions,
    );
  }
}

final quizProvider = NotifierProvider<QuizNotifier, QuizState>(() {
  return QuizNotifier();
});

class QuizNotifier extends Notifier<QuizState> {
  StoryModel? _story;

  @override
  QuizState build() {
    return QuizState();
  }

  void initQuiz(StoryModel story) {
    _story = story;
    state = QuizState();
  }

  void submitAnswer(String answer) {
    if (state.hasAnswered) return;
    if (_story?.quizzes == null || _story!.quizzes!.isEmpty) return;

    final currentQuiz = _story!.quizzes![state.currentQuestionIndex];
    final isCorrect = answer == currentQuiz.answer;
    
    final newFailed = Set<int>.from(state.failedQuestions);
    if (!isCorrect) {
      newFailed.add(state.currentQuestionIndex);
    }
    
    state = state.copyWith(
      hasAnswered: true,
      isCorrect: isCorrect,
      selectedAnswer: answer,
      failedQuestions: newFailed,
    );
  }
  
  void nextQuestion() {
    if (_story?.quizzes == null) return;
    
    if (state.currentQuestionIndex < _story!.quizzes!.length - 1) {
      state = QuizState(
        currentQuestionIndex: state.currentQuestionIndex + 1,
        failedQuestions: state.failedQuestions,
      );
    } else {
      state = state.copyWith(isFinished: true);
    }
  }
  
  void resetQuiz() {
    state = QuizState(
      currentQuestionIndex: state.currentQuestionIndex,
      failedQuestions: state.failedQuestions,
    );
  }
}
