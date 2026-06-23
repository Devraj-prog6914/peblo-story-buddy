import 'quiz.dart';

class ComicFrame {
  final String image;
  final String text;

  ComicFrame({
    required this.image,
    required this.text,
  });

  factory ComicFrame.fromJson(Map<String, dynamic> json) {
    return ComicFrame(
      image: json['image'],
      text: json['text'],
    );
  }
}

class StoryModel {
  final String id;
  final String title;
  final String category;
  final String language;
  final String duration;
  final bool isFavorite;
  final List<ComicFrame> frames;
  final List<QuizModel>? quizzes;

  StoryModel({
    required this.id,
    required this.title,
    required this.category,
    required this.language,
    required this.duration,
    this.isFavorite = false,
    required this.frames,
    this.quizzes,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      language: json['language'] ?? 'English',
      duration: json['duration'],
      isFavorite: json['isFavorite'] ?? false,
      frames: (json['frames'] as List).map((f) => ComicFrame.fromJson(f)).toList(),
      quizzes: json['quiz'] != null 
          ? (json['quiz'] is List 
              ? (json['quiz'] as List).map((q) => QuizModel.fromJson(q)).toList() 
              : [QuizModel.fromJson(json['quiz'])])
          : null,
    );
  }

  StoryModel copyWith({bool? isFavorite}) {
    return StoryModel(
      id: id,
      title: title,
      category: category,
      language: language,
      duration: duration,
      isFavorite: isFavorite ?? this.isFavorite,
      frames: frames,
      quizzes: quizzes,
    );
  }
}
