
Peblo Story Buddy & Quiz Component

This project was built for the Peblo Internship Challenge using Flutter. The complete implementation and main source code are available inside the "lib" folder.

The app includes an AI Story Buddy that reads stories using Text-to-Speech and automatically transitions into an interactive quiz.

Tech Choice & State Management

I used Flutter because it provides a smooth, lightweight experience with a single codebase for Android and iOS.

For state management, I used Riverpod 3.x ("Notifier" & "NotifierProvider").

- "storyProvider" manages story states like loading, playing, finished, and error.
- "quizProvider" handles quiz visibility and results.

Once the story finishes, the app automatically triggers the quiz using state changes, keeping the flow clean and reactive.

Dynamic Quiz System

The quiz is completely data-driven. Questions and options are generated from a JSON-like structure, so the UI can handle different quiz data without changing the code.

Audio & Error Handling

Using flutter_tts, I managed all audio states:

- Loading → shows progress
- Playing → shows active story mode
- Finished → opens quiz
- Error → provides retry option

Performance & Improvements

To keep it smooth on mid-range devices:

- Used Riverpod for optimized rebuilds
- Added "const" widgets where possible
- Avoided heavy assets
- Used lightweight animations

AI Usage

I used AI tools for initial guidance and structure, but implemented and improved the final solution myself.

AI suggested using the older Riverpod "StateNotifier", but I updated it to the modern "Notifier" approach.

I also improved the quiz animation by moving the shake effect from individual answer buttons to the complete quiz card for a smoother experience.

Created for the Peblo Internship Challenge.