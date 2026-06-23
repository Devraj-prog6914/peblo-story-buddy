import 'dart:typed_data';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import '../../../models/story.dart';
import '../../audio/services/tts_service.dart';

enum PlayerStatus { initial, loading, playing, paused, error, finished }

class StoryPlayerState {
  final PlayerStatus status;
  final int currentFrameIndex;
  final String? highlightedWord;
  final int? wordStartIndex;
  final int? wordEndIndex;
  final TtsResponse? currentTts;

  StoryPlayerState({
    this.status = PlayerStatus.initial,
    this.currentFrameIndex = 0,
    this.highlightedWord,
    this.wordStartIndex,
    this.wordEndIndex,
    this.currentTts,
  });

  StoryPlayerState copyWith({
    PlayerStatus? status,
    int? currentFrameIndex,
    String? highlightedWord,
    int? wordStartIndex,
    int? wordEndIndex,
    TtsResponse? currentTts,
  }) {
    return StoryPlayerState(
      status: status ?? this.status,
      currentFrameIndex: currentFrameIndex ?? this.currentFrameIndex,
      highlightedWord: highlightedWord ?? this.highlightedWord,
      wordStartIndex: wordStartIndex ?? this.wordStartIndex,
      wordEndIndex: wordEndIndex ?? this.wordEndIndex,
      currentTts: currentTts ?? this.currentTts,
    );
  }
}

final storyPlayerProvider = NotifierProvider<StoryPlayerNotifier, StoryPlayerState>(() {
  return StoryPlayerNotifier();
});

class StoryPlayerNotifier extends Notifier<StoryPlayerState> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final TtsService _ttsService = TtsService();
  StoryModel? _story;

  // Cache for frame TTS responses to ensure seamless transitions
  late List<TtsResponse?> _frameTtsCache;
  bool _isDisposed = false;

  Timer? _simulatedTimer;
  double _simulatedTime = 0.0;

  @override
  StoryPlayerState build() {
    _audioPlayer.onPositionChanged.listen((Duration p) {
      if (state.currentTts != null && !state.currentTts!.isSimulated) {
        _updateKaraokeHighlight(p.inMilliseconds / 1000.0);
      }
    });
    
    _audioPlayer.onPlayerComplete.listen((_) {
      if (state.currentTts != null && !state.currentTts!.isSimulated) {
        _playNextFrame();
      }
    });

    ref.onDispose(() {
      _isDisposed = true;
      _audioPlayer.dispose();
      _simulatedTimer?.cancel();
      _ttsService.stopSimulatedAudio();
    });

    return StoryPlayerState();
  }

  void initStory(StoryModel story) {
    _story = story;
    _frameTtsCache = List.filled(story.frames.length, null);
    _isDisposed = false;
    
    _simulatedTimer?.cancel();
    _ttsService.stopSimulatedAudio();
    
    _playFrame(0);
  }

  Future<void> _playFrame(int frameIndex) async {
    if (_story == null || _isDisposed) return;
    
    if (frameIndex >= _story!.frames.length) {
      state = state.copyWith(status: PlayerStatus.finished);
      return;
    }

    final frame = _story!.frames[frameIndex];
    state = state.copyWith(
      status: _frameTtsCache[frameIndex] == null ? PlayerStatus.loading : PlayerStatus.playing,
      currentFrameIndex: frameIndex,
      highlightedWord: null,
      wordStartIndex: null,
      wordEndIndex: null,
    );

    // Fetch TTS if not cached
    TtsResponse? ttsResponse = _frameTtsCache[frameIndex];
    if (ttsResponse == null) {
      ttsResponse = await _ttsService.fetchAudioWithTimestamps(frame.text, _story!.language);
      if (_isDisposed) return;
      _frameTtsCache[frameIndex] = ttsResponse;
    }

    if (ttsResponse != null) {
      state = state.copyWith(status: PlayerStatus.playing, currentTts: ttsResponse);
      
      // JIT Prefetch the next frame's image to ensure smooth visual transitions
      if (frameIndex + 1 < _story!.frames.length) {
        final nextImgUrl = _story!.frames[frameIndex + 1].image;
        if (nextImgUrl.startsWith('http')) {
           DefaultCacheManager().downloadFile(nextImgUrl).catchError((_) => null);
        }
        // Background prefetch the next audio frame so it's ready instantly!
        _prefetchAudio(frameIndex + 1);
      }
      
      if (ttsResponse.isSimulated) {
        _startSimulatedPlayback(frame.text);
      } else {
        await _audioPlayer.play(BytesSource(Uint8List.fromList(ttsResponse.audioBytes!)));
      }
    } else {
      state = state.copyWith(status: PlayerStatus.error);
    }
  }

  Future<void> _prefetchAudio(int frameIndex) async {
    if (_story == null || frameIndex >= _story!.frames.length) return;
    if (_frameTtsCache[frameIndex] != null) return; // Already cached
    
    final frame = _story!.frames[frameIndex];
    final response = await _ttsService.fetchAudioWithTimestamps(frame.text, _story!.language);
    if (!_isDisposed) {
      _frameTtsCache[frameIndex] = response;
    }
  }

  void _playNextFrame() {
    _playFrame(state.currentFrameIndex + 1);
  }

  void _startSimulatedPlayback(String text) {
    _simulatedTime = 0.0;
    _ttsService.playSimulatedAudio(text, _story!.language);
    
    final totalDuration = state.currentTts!.alignments.isNotEmpty 
        ? state.currentTts!.alignments.last.endTime 
        : 2.0;
    
    _simulatedTimer?.cancel();
    _simulatedTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (state.status != PlayerStatus.playing) return;
      
      _simulatedTime += 0.1;
      _updateKaraokeHighlight(_simulatedTime);
      
      if (_simulatedTime >= totalDuration + 0.5) {
        timer.cancel();
        _playNextFrame();
      }
    });
  }

  void _updateKaraokeHighlight(double currentTimeSeconds) {
    if (state.currentTts == null || _story == null) return;
    
    for (var alignment in state.currentTts!.alignments) {
      if (currentTimeSeconds >= alignment.startTime && currentTimeSeconds <= alignment.endTime) {
        
        if (state.highlightedWord != alignment.word) {
          state = state.copyWith(
            highlightedWord: alignment.word,
            wordStartIndex: alignment.startIndex,
            wordEndIndex: alignment.endIndex,
          );
        }
        return;
      }
    }
    
    if (state.highlightedWord != null) {
      state = state.copyWith(highlightedWord: null, wordStartIndex: null, wordEndIndex: null);
    }
  }

  Future<void> pause() async {
    if (state.currentTts?.isSimulated == true) {
      await _ttsService.stopSimulatedAudio();
    } else {
      await _audioPlayer.pause();
    }
    state = state.copyWith(status: PlayerStatus.paused);
  }

  Future<void> resume() async {
    if (state.currentTts?.isSimulated == true) {
      // Replay the current frame for simplicity in simulation
      _startSimulatedPlayback(_story!.frames[state.currentFrameIndex].text);
    } else {
      await _audioPlayer.resume();
    }
    state = state.copyWith(status: PlayerStatus.playing);
  }

  Future<void> replayStory() async {
    _simulatedTimer?.cancel();
    _ttsService.stopSimulatedAudio();
    _audioPlayer.stop();
    _playFrame(0);
  }
}
