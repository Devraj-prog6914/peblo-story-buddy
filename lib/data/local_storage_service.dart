import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/story.dart';

class LocalStorageService {
  Future<List<StoryModel>> fetchStories() async {
    try {
      final String response = await rootBundle.loadString('assets/data/stories.json');
      final data = await json.decode(response);
      
      return (data['stories'] as List)
          .map((storyJson) => StoryModel.fromJson(storyJson))
          .toList();
    } catch (e) {
      print("Error loading stories: $e");
      return [];
    }
  }
}
