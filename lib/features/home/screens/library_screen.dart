import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/home_provider.dart';
import '../widgets/category_section.dart';
import '../../story/screens/story_player_screen.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hi, Little Explorer! 👋',
                          style: TextStyle(
                            color: Color(0xFF8F9BB3),
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Nunito',
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Ready for a story?',
                          style: TextStyle(
                            color: Color(0xFF2D3142),
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            fontFamily: 'Nunito',
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF6584).withValues(alpha: 0.2),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF6584).withValues(alpha: 0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ]
                      ),
                      child: const Center(
                        child: Text('👦', style: TextStyle(fontSize: 24)),
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ]
                  ),
                  child: TextField(
                    onChanged: (text) {
                      ref.read(searchQueryProvider.notifier).setQuery(text);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search for magic, space, dragons...',
                      hintStyle: const TextStyle(
                        color: Color(0xFFC5CEE0),
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Nunito',
                        fontSize: 15,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF8F9BB3), size: 26),
                      suffixIcon: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.tune_rounded, color: Color(0xFF6C63FF), size: 20),
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 18),
                    ),
                  ),
                ),
              ),

              // Featured banner
              GestureDetector(
                onTap: () {
                  // Find "The Magic Compass" or fallback to first story
                  final stories = ref.read(storiesProvider).value;
                  if (stories != null && stories.isNotEmpty) {
                    final targetStory = stories.firstWhere((s) => s.title == 'The Magic Compass', orElse: () => stories.first);
                    // Import is handled at the top
                    Navigator.push(context, MaterialPageRoute(builder: (context) => StoryPlayerScreen(story: targetStory)));
                  }
                },
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                  height: 160,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF8D85FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ]
                ),
                child: Stack(
                  children: [
                    // Decorative circles
                    Positioned(
                      right: -30,
                      top: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 40,
                      bottom: -40,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'STORY OF THE DAY',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'The Magic\nCompass',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    fontFamily: 'Nunito',
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Play button
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.2),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                )
                              ]
                            ),
                            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 36),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

              // Language filters
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: ['All', 'English', 'Hindi'].map((lang) {
                      final selectedLanguage = ref.watch(selectedLanguageProvider);
                      final isSelected = selectedLanguage == lang;
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: ChoiceChip(
                          label: Text(
                            lang == 'All' ? 'All Languages' : lang,
                            style: TextStyle(
                              color: isSelected ? Colors.white : const Color(0xFF2D3142),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Nunito',
                              fontSize: 15,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: const Color(0xFFFF6584),
                          backgroundColor: Colors.white,
                          elevation: isSelected ? 4 : 0,
                          pressElevation: 2,
                          shadowColor: const Color(0xFFFF6584).withValues(alpha: 0.3),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(
                              color: isSelected ? Colors.transparent : Colors.grey.withValues(alpha: 0.2),
                            ),
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              ref.read(selectedLanguageProvider.notifier).setLanguage(lang);
                            }
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              
              const SizedBox(height: 12),

              // Categories list
              if (categoriesAsync.isEmpty)
                const Center(child: Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ))
              else
                ...categoriesAsync.map((category) => CategorySection(category: category)),
                
              const SizedBox(height: 40), // Bottom padding
            ],
          ),
        ),
      ),
      
    );
  }
}

