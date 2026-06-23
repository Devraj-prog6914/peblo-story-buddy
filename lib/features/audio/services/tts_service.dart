import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_tts/flutter_tts.dart';

class WordAlignment {
  final String word;
  final double startTime;
  final double endTime;
  final int startIndex;
  final int endIndex;

  WordAlignment({
    required this.word,
    required this.startTime,
    required this.endTime,
    required this.startIndex,
    required this.endIndex,
  });
}

class TtsResponse {
  final List<int>? audioBytes;
  final List<WordAlignment> alignments;
  final bool isSimulated; // If true, play audio externally using flutter_tts

  TtsResponse({this.audioBytes, required this.alignments, this.isSimulated = false});
}

class TtsService {
  final String _apiKey = "sk_0a72b0000dcce0b6dfc85d69e74d5a797ce67b446830e3df";
  final String _voiceId = "EXAVITQu4vr4xnSDxMaL"; // Bella
  
  final FlutterTts _flutterTts = FlutterTts();
  
  TtsService() {
    _flutterTts.setSpeechRate(0.4);
    _flutterTts.setPitch(1.2);
  }

  Future<void> playSimulatedAudio(String text, String language) async {
    if (language == "Hindi") {
      await _flutterTts.setLanguage("hi-IN");
    } else {
      await _flutterTts.setLanguage("en-US");
    }
    await _flutterTts.speak(text);
  }

  Future<void> stopSimulatedAudio() async {
    await _flutterTts.stop();
  }

  Future<TtsResponse?> fetchAudioWithTimestamps(String text, String language) async {
    final url = Uri.parse("https://api.elevenlabs.io/v1/text-to-speech/$_voiceId/with-timestamps");
    
    // Choose model based on language
    final modelId = language == "Hindi" ? "eleven_multilingual_v2" : "eleven_turbo_v2";
    
    try {
      final response = await http.post(
        url,
        headers: {
          "xi-api-key": _apiKey,
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "text": text,
          "model_id": modelId,
          "voice_settings": {
            "stability": 0.5,
            "similarity_boost": 0.75
          }
        })
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String audioBase64 = data['audio_base64'];
        final alignmentData = data['alignment'];
        
        final audioBytes = base64Decode(audioBase64);
        
        final List<String> characters = List<String>.from(alignmentData['characters']);
        final List<double> startTimes = List<double>.from(alignmentData['character_start_times_seconds'].map((e) => e.toDouble()));
        final List<double> endTimes = List<double>.from(alignmentData['character_end_times_seconds'].map((e) => e.toDouble()));
        
        final alignments = _groupCharactersIntoWords(characters, startTimes, endTimes);
        
        return TtsResponse(audioBytes: audioBytes, alignments: alignments);
      } else {
        print("ElevenLabs API Error: ${response.statusCode} - ${response.body}");
        return _generateSimulatedResponse(text);
      }
    } catch (e) {
      print("TTS Error: $e");
      return _generateSimulatedResponse(text);
    }
  }

  TtsResponse _generateSimulatedResponse(String text) {
    // Fallback: estimate 0.35 seconds per word
    final wordsList = text.split(RegExp(r'\s+'));
    List<WordAlignment> words = [];
    double currentTime = 0;
    int charIndex = 0;

    for (var w in wordsList) {
      if (w.isEmpty) continue;
      int wordStart = text.indexOf(w, charIndex);
      if (wordStart == -1) wordStart = charIndex;
      int wordEnd = wordStart + w.length;

      words.add(WordAlignment(
        word: w,
        startTime: currentTime,
        endTime: currentTime + 0.35,
        startIndex: wordStart,
        endIndex: wordEnd,
      ));
      
      currentTime += 0.35;
      charIndex = wordEnd;
    }

    return TtsResponse(alignments: words, isSimulated: true);
  }

  List<WordAlignment> _groupCharactersIntoWords(List<String> chars, List<double> starts, List<double> ends) {
    List<WordAlignment> words = [];
    String currentWord = "";
    double currentStart = -1;
    int currentIndex = 0;
    int wordStartIndex = 0;

    for (int i = 0; i < chars.length; i++) {
      final char = chars[i];
      if (char.trim().isEmpty) {
        if (currentWord.isNotEmpty) {
          words.add(WordAlignment(
            word: currentWord,
            startTime: currentStart,
            endTime: ends[i - 1],
            startIndex: wordStartIndex,
            endIndex: i,
          ));
          currentWord = "";
          currentStart = -1;
        }
      } else {
        if (currentWord.isEmpty) {
          currentStart = starts[i];
          wordStartIndex = i;
        }
        currentWord += char;
      }
    }

    if (currentWord.isNotEmpty) {
      words.add(WordAlignment(
        word: currentWord,
        startTime: currentStart,
        endTime: ends.last,
        startIndex: wordStartIndex,
        endIndex: chars.length,
      ));
    }

    return words;
  }
}
