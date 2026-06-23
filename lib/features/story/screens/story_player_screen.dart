import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../models/story.dart';
import '../providers/story_provider.dart';
import '../widgets/karaoke_text.dart';
import '../../quiz/screens/quiz_transition_screen.dart';

class StoryPlayerScreen extends ConsumerStatefulWidget {
  final StoryModel story;

  const StoryPlayerScreen({super.key, required this.story});

  @override
  ConsumerState<StoryPlayerScreen> createState() => _StoryPlayerScreenState();
}

class _StoryPlayerScreenState extends ConsumerState<StoryPlayerScreen> {
  int _lastFrameIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(storyPlayerProvider.notifier).initStory(widget.story);
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(storyPlayerProvider);
    final notifier = ref.read(storyPlayerProvider.notifier);

    // If finished, navigate to quiz
    ref.listen<StoryPlayerState>(storyPlayerProvider, (previous, next) {
      if (next.status == PlayerStatus.finished) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => QuizTransitionScreen(story: widget.story),
          ),
        );
      }
    });

    final frameIndex = playerState.currentFrameIndex;
    final currentFrame = widget.story.frames.length > frameIndex 
        ? widget.story.frames[frameIndex] 
        : widget.story.frames.last;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.8),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
        ).animate().scale(duration: 300.ms),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8EAF6),
              Color(0xFFFFF3E0),
            ],
          ),
        ),
        child: Column(
          children: [
            // Illustration Area (Comic Frame)
            Expanded(
              flex: 5,
              child: SafeArea(
                bottom: false,
                child: Container(
                  margin: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(32),
                    child: Builder(
                      key: ValueKey("img_${currentFrame.image}"),
                      builder: (context) {
                        final isNetwork = currentFrame.image.startsWith('http');
                        return isNetwork
                            ? CachedNetworkImage(
                                imageUrl: currentFrame.image,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF))),
                                errorWidget: (context, url, error) => Image.asset(
                                  widget.story.frames.isNotEmpty ? widget.story.frames[0].image : currentFrame.image,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Image.asset(
                                currentFrame.image,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => const Center(child: Icon(Icons.image_not_supported_rounded, size: 50, color: Colors.grey)),
                              );
                      },
                    )
                    .animate(key: ValueKey("anim_${currentFrame.image}"))
                    .fadeIn(duration: 500.ms)
                    .scaleXY(begin: 1.0, end: 1.15, duration: 15.seconds, curve: Curves.easeInOutSine)
                    .slide(begin: Offset.zero, end: const Offset(0.02, 0.02), duration: 15.seconds, curve: Curves.easeInOutSine),
                  ),
                ),
              ),

            ),
            
            // Text and Karaoke Area
            Expanded(
              flex: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.8),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(40)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))
                  ]
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    if (playerState.status == PlayerStatus.loading)
                      Column(
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 16),
                          const Text("Preparing your magical story ✨", 
                            style: TextStyle(fontFamily: 'Nunito', fontSize: 18, fontWeight: FontWeight.bold)),
                        ],
                      ).animate().fadeIn()
                    else if (playerState.status == PlayerStatus.error)
                      const Text("Oops! Story voice failed. Try again", 
                        style: TextStyle(color: Colors.red, fontFamily: 'Nunito', fontSize: 18, fontWeight: FontWeight.bold))
                    else
                      Expanded(
                        child: SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          child: KaraokeText(
                            text: currentFrame.text,
                            startHighlight: playerState.wordStartIndex,
                            endHighlight: playerState.wordEndIndex,
                          ),
                        ),
                      ),
                      
                    // Controls Area
                    Padding(
                      padding: const EdgeInsets.only(bottom: 30, top: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.replay_10_rounded, size: 40),
                            color: Theme.of(context).colorScheme.primary,
                            onPressed: () => notifier.replayStory(),
                          ).animate(onPlay: (controller) => controller.repeat(reverse: true))
                           .scale(begin: const Offset(1,1), end: const Offset(1.1, 1.1), duration: 1.seconds),
                          
                          const SizedBox(width: 24),
                          
                          GestureDetector(
                            onTap: () {
                              if (playerState.status == PlayerStatus.playing) {
                                notifier.pause();
                              } else if (playerState.status == PlayerStatus.paused) {
                                notifier.resume();
                              }
                            },
                            child: Container(
                              width: 70,
                              height: 70,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.secondary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.4),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  )
                                ]
                              ),
                              child: Icon(
                                playerState.status == PlayerStatus.playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 40,
                                color: Colors.white,
                              ),
                            ),
                          ).animate(target: playerState.status == PlayerStatus.paused ? 1 : 0)
                           .scale(end: const Offset(1.1, 1.1), duration: 300.ms, curve: Curves.elasticOut),
                          
                          const SizedBox(width: 24),
                          
                          // Linear Progress
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: LinearProgressIndicator(
                                value: widget.story.frames.isEmpty ? 0 : (frameIndex + 1) / widget.story.frames.length,
                                minHeight: 12,
                                backgroundColor: Colors.grey[300],
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
