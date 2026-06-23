import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'library_screen.dart';

class NavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) {
    state = index;
  }
}

final navIndexProvider = NotifierProvider<NavIndexNotifier, int>(() {
  return NavIndexNotifier();
});

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(navIndexProvider);

    final screens = [
      const LibraryScreen(),
      const Scaffold(
        backgroundColor: Color(0xFFF4F7FC),
        body: Center(child: Text("Favorites - Coming Soon!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF8F9BB3)))),
      ),
      const Scaffold(
        backgroundColor: Color(0xFFF4F7FC),
        body: Center(child: Text("Profile - Coming Soon!", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF8F9BB3)))),
      ),
    ];

    return Scaffold(
      body: screens[currentIndex],
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(35),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ]
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(context, ref, Icons.home_rounded, 'Home', 0, currentIndex),
              _buildNavItem(context, ref, Icons.favorite_rounded, 'Favorites', 1, currentIndex),
              _buildNavItem(context, ref, Icons.person_rounded, 'Profile', 2, currentIndex),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, WidgetRef ref, IconData icon, String label, int index, int currentIndex) {
    final isSelected = index == currentIndex;
    return GestureDetector(
      onTap: () => ref.read(navIndexProvider.notifier).setIndex(index),
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 80,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? const Color(0xFF6C63FF) : const Color(0xFFC5CEE0),
            ),
            const SizedBox(height: 4),
            if (isSelected)
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: Color(0xFF6C63FF),
                  shape: BoxShape.circle,
                ),
              )
          ],
        ),
      ),
    );
  }
}
