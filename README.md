# Peblo Story Buddy & Quiz Component

This project is a Flutter application developed as part of the Peblo Internship Challenge. It features an AI Story Buddy that reads a short story using text-to-speech and seamlessly transitions into a data-driven interactive quiz.

## 1. Framework Choice & Why

I chose **Flutter** to build this application. Flutter allows for a single codebase to deploy across both iOS and Android natively, which aligns well with the constraints of targeting mid-range Android devices. Dart's "ahead-of-time" (AOT) compilation ensures smooth, lightweight performance, while its incredibly rich animation APIs make it easy to craft a joyful, kid-friendly UX.

## 2. Managing the Transition State (Audio Ending -> Quiz Appearing)

To manage state robustly, I used **Riverpod 3.x (`Notifier` and `NotifierProvider`)**. 
- `storyProvider` manages the Text-to-Speech (TTS) states: `initial`, `loading`, `playing`, `stopped`, `finished`, `error`.
- `quizProvider` manages the Quiz states: `hidden`, `visible`, `success`.

In the `HomeScreen`, I set up a `ref.listen` on the `storyProvider`. When the TTS state transitions to `finished`, it immediately triggers `ref.read(quizProvider.notifier).showQuiz()`. This makes the transition purely data-driven and ensures the UI automatically reacts, avoiding imperative callback spaghetti.

## 3. Data-Driven Quiz Engine

The Quiz UI is completely decoupled from the data. The `QuizNotifier` initializes with a simulated JSON payload:
```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```
The UI iterates over `quizData.options.map(...)` to dynamically generate buttons. If the backend sends 3, 4, or 5 options, the UI adapts seamlessly without requiring code changes.

## 4. Caching Approach

Since the prompt uses standard TTS (`flutter_tts`), the audio is synthesized dynamically rather than downloaded. 
**If we were to fetch remote audio (e.g., ElevenLabs API):** 
I would implement a caching layer using a package like `just_audio` paired with a local file cache (e.g., `path_provider` + `dio` to download and save the `.mp3`). 
- **Flow**: Check if the audio file exists locally -> If yes, play local file -> If no, download to temp directory, cache it, and play. This ensures bandwidth is saved and playback is instantaneous on subsequent reads, a crucial factor for mid-range devices on slow networks.

## 5. Handling Audio Loading and Failure States

The `flutter_tts` package has callbacks for `Start`, `Completion`, and `Error`.
- **Loading**: When the user taps "Read Me a Story", the state is immediately set to `loading`. The UI displays a `CircularProgressIndicator`.
- **Playing**: When the TTS engine fires the `StartHandler`, the state updates to `playing`, showing a "Stop" button and animating the AI Buddy's face.
- **Error**: If `speak()` returns an error or the `ErrorHandler` is triggered, the state switches to `error`. The UI renders a graceful "Oops! Something went wrong" message and allows the user to tap the "Read Me a Story" button to retry. The app never hangs or crashes.

## 6. Performance Optimization & Lightweight Design

To ensure smooth 60fps performance on a 3GB RAM mid-range Android device:
- **Riverpod**: Used localized state updates. `ref.watch` only rebuilds the widgets that depend on it, rather than entire widget trees.
- **`const` Constructors**: Sprinkled `const` throughout the widget tree to prevent unnecessary rebuilds.
- **Animations**: Used `flutter_animate` which is highly optimized for performance. Shake and Confetti animations are pre-calculated.
- **Image/Asset footprint**: Relied on Material icons and procedural CSS-like styling (borders, shadows) rather than heavy image assets, keeping the memory footprint exceptionally small.

## 7. AI Usage & Judgment

I used AI to help bootstrap the initial boilerplate and structure the Riverpod state management.
- **Suggestion Rejected**: The AI initially suggested using the older `StateNotifier` API for Riverpod. I rejected this and migrated the code to Riverpod 3.x's `Notifier` API, which is the modern standard, safer, and recommended by the creator.
- **What didn't work**: Initially, I tried putting the shake animation directly on the answer buttons when tapped. This caused layout jumps and clipped shadows.
- **How I resolved it**: I moved the `.shake()` modifier to the parent `QuizCard` container. Now, when a wrong answer is tapped, the entire card shakes, which feels much more cohesive and impactful.

---
*Created for the Peblo Internship Challenge*
