import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/story.dart';
import '../../../data/local_storage_service.dart';

final localStorageProvider = Provider((ref) => LocalStorageService());

final storiesProvider = FutureProvider<List<StoryModel>>((ref) async {
  final storage = ref.watch(localStorageProvider);
  return storage.fetchStories();
});

class SelectedLanguageNotifier extends Notifier<String> {
  @override
  String build() => 'All';
  
  void setLanguage(String lang) {
    state = lang;
  }
}

final selectedLanguageProvider = NotifierProvider<SelectedLanguageNotifier, String>(() {
  return SelectedLanguageNotifier();
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

final categoriesProvider = Provider<List<String>>((ref) {
  final storiesAsync = ref.watch(storiesProvider);
  final selectedLanguage = ref.watch(selectedLanguageProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  
  return storiesAsync.when(
    data: (stories) {
      final filteredStories = stories.where((s) {
        final matchesLanguage = selectedLanguage == 'All' || s.language == selectedLanguage;
        final matchesSearch = s.title.toLowerCase().contains(searchQuery);
        return matchesLanguage && matchesSearch;
      }).toList();
          
      final categories = filteredStories.map((e) => e.category).toSet().toList();
      categories.sort();
      return categories;
    },
    loading: () => [],
    error: (_, __) => [],
  );
});

final storiesByCategoryProvider = Provider.family<List<StoryModel>, String>((ref, category) {
  final storiesAsync = ref.watch(storiesProvider);
  final selectedLanguage = ref.watch(selectedLanguageProvider);
  final searchQuery = ref.watch(searchQueryProvider).toLowerCase();
  
  return storiesAsync.when(
    data: (stories) {
      return stories.where((s) {
        final matchesCategory = s.category == category;
        final matchesLanguage = selectedLanguage == 'All' || s.language == selectedLanguage;
        final matchesSearch = s.title.toLowerCase().contains(searchQuery);
        return matchesCategory && matchesLanguage && matchesSearch;
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
