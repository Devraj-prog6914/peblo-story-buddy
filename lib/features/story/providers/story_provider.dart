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

  List<int> _frameStartOffsets = [];
  String _fullText = "";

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
        state = state.copyWith(status: PlayerStatus.finished);
      }
    });

    ref.onDispose(() {
      _audioPlayer.dispose();
      _simulatedTimer?.cancel();
      _ttsService.stopSimulatedAudio();
    });

    return StoryPlayerState();
  }

  void initStory(StoryModel story) {
    _story = story;
    state = StoryPlayerState();
    _simulatedTimer?.cancel();
    _ttsService.stopSimulatedAudio();
    
    _fullText = "";
    _frameStartOffsets = [];
    for (var frame in story.frames) {
      _frameStartOffsets.add(_fullText.length);
      _fullText += frame.text + " ";
    }
    
    _loadFullStoryAudio();
  }

  Future<void> _loadFullStoryAudio() async {
    if (_story == null) return;
    
    state = state.copyWith(status: PlayerStatus.loading, currentFrameIndex: 0);
    
    final ttsResponse = await _ttsService.fetchAudioWithTimestamps(_fullText, _story!.language);
    
    if (ttsResponse != null) {
      state = state.copyWith(status: PlayerStatus.playing, currentTts: ttsResponse);
      
      // JIT Prefetch the very first dynamic frame
      if (_story!.frames.length > 1 && _story!.frames[1].image.startsWith('http')) {
         DefaultCacheManager().downloadFile(_story!.frames[1].image).catchError((_) => null);
      }
      
      if (ttsResponse.isSimulated) {
        _startSimulatedPlayback();
      } else {
        await _audioPlayer.play(BytesSource(Uint8List.fromList(ttsResponse.audioBytes!)));
      }
    } else {
      state = state.copyWith(status: PlayerStatus.error);
    }
  }

  void _startSimulatedPlayback() {
    _simulatedTime = 0.0;
    _ttsService.playSimulatedAudio(_fullText, _story!.language);
    
    final totalDuration = state.currentTts!.alignments.last.endTime;
    
    _simulatedTimer?.cancel();
    _simulatedTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (state.status != PlayerStatus.playing) return;
      
      _simulatedTime += 0.1;
      _updateKaraokeHighlight(_simulatedTime);
      
      if (_simulatedTime >= totalDuration + 1.0) {
        timer.cancel();
        state = state.copyWith(status: PlayerStatus.finished);
      }
    });
  }

  void _updateKaraokeHighlight(double currentTimeSeconds) {
    if (state.currentTts == null || _story == null) return;
    
    for (var alignment in state.currentTts!.alignments) {
      if (currentTimeSeconds >= alignment.startTime && currentTimeSeconds <= alignment.endTime) {
        
        int activeFrame = 0;
        for (int i = 0; i < _frameStartOffsets.length; i++) {
          if (alignment.startIndex >= _frameStartOffsets[i]) {
            activeFrame = i;
          } else {
            break;
          }
        }
        
        int relativeStart = alignment.startIndex - _frameStartOffsets[activeFrame];
        int relativeEnd = alignment.endIndex - _frameStartOffsets[activeFrame];
        
        if (state.highlightedWord != alignment.word || state.currentFrameIndex != activeFrame) {
          
          // JIT Prefetch the next frame when frame changes
          if (state.currentFrameIndex != activeFrame && activeFrame + 1 < _story!.frames.length) {
            final nextImgUrl = _story!.frames[activeFrame + 1].image;
            if (nextImgUrl.startsWith('http')) {
              DefaultCacheManager().downloadFile(nextImgUrl).catchError((_) => null);
            }
          }
          
          state = state.copyWith(
            currentFrameIndex: activeFrame,
            highlightedWord: alignment.word,
            wordStartIndex: relativeStart,
            wordEndIndex: relativeEnd,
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
      // flutter_tts doesn't support easy resume from text offset, so we just replay for simplicity
      // or we can let the timer continue but speech is out of sync.
      // A full replay is safer for kids app
      _startSimulatedPlayback();
    } else {
      await _audioPlayer.resume();
    }
    state = state.copyWith(status: PlayerStatus.playing);
  }

  Future<void> replayStory() async {
    if (state.currentTts?.isSimulated == true) {
      _simulatedTimer?.cancel();
      _ttsService.stopSimulatedAudio();
      state = state.copyWith(status: PlayerStatus.playing, currentFrameIndex: 0);
      _startSimulatedPlayback();
    } else {
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.resume();
      state = state.copyWith(status: PlayerStatus.playing, currentFrameIndex: 0);
    }
  }
}
