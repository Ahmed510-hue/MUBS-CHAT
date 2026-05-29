<!-- Copilot / AI agent instructions for the MUBS Chat (mad) Flutter app -->
# Quick Orientation

This is a multi-platform Flutter app (Android, iOS, web, Windows, macOS, Linux) built under the `mad/` folder. Key runtime entry is `lib/main.dart` which bootstraps the app and registers routes (`/`, `/set_profile`, `/chat`).

Keep guidance short and actionable — focus on files referenced below and follow existing patterns.

# Big-picture architecture

- Frontend UI: `lib/screens/` (screens are small, focused widgets). Examples: `welcome.dart`, `chat.dart`, `settings_screen.dart`, `set_profile.dart`.
- App state: `lib/state/app_state.dart` — a single `ValueNotifier<bool> darkModeNotifier` controls dark mode across the app.
- Services: `lib/services/` — platform-agnostic helpers. `ai_service.dart` encapsulates calls to the Google generative language API.
- Widgets: `lib/widgets/` contains reusable UI components (drawer, etc.).
- Persistence: `shared_preferences` is used throughout to persist small user settings and profile data. See `lib/screens/settings_screen.dart` and `lib/main.dart` for examples.

# Important design & patterns to follow

- Routing: The app uses `MaterialApp.onGenerateRoute` in `lib/main.dart`. Prefer adding new routes here rather than using `Navigator.push` with MaterialPageRoute inline everywhere.
- Theme/state: `darkModeNotifier` is the single global for theme state; update it through its `value` and persist in `SharedPreferences` (see `main.dart` and `settings_screen.dart`).
- Platform differences: The project intentionally handles images differently on web vs mobile:
  - Web stores `imageBytes` as base64 in `SharedPreferences` (see `settings_screen.dart`).
  - Mobile stores `imagePath` and expects file access via `path_provider`.
  Keep that split when editing profile/image flows.
- Preferences keys: common keys include `darkMode`, `notifications`, `name`, `course`, `contact`, `description`, `imagePath` and `imageBytes`.

# AI & external integrations

- `lib/services/ai_service.dart` calls the Generative Language endpoint directly (uses `http` and encodes images as base64). Note: a hard-coded API key exists in that file — treat as sensitive and prefer migrating to secure storage or environment variables.
- Dependencies of interest (see `pubspec.yaml`): `shared_preferences`, `image_picker`, `file_picker`, `path_provider`, `google_generative_ai`, `http`.

# Build / test / run workflows

Use the Flutter CLI from the project root (`mad/`). Common commands:

  - `flutter pub get` — fetch deps
  - `flutter analyze` — static analysis (project includes `analysis_options.yaml` with `flutter_lints`)
  - `flutter test` — run unit/widget tests (there is a `test/widget_test.dart`)
  - `flutter run -d <device>` — run on desktop/web/mobile (`-d chrome` for web)
  - `flutter build apk|appbundle|ios|web|windows|macos|linux` — produce release artifacts

On Windows (dev environment in this repo), use the standard `cmd.exe` commands above.

# Code conventions & expectations

- Follow existing small-widget approach: screens are composed of smaller widgets; prefer adding small helper widgets in `lib/widgets/`.
- Keep stateful logic inside screens or `lib/services/` (avoid sprawling global state). Persist simple flags via `SharedPreferences` as already done by the project.
- Linting: The repo uses `flutter_lints`; prefer not to circumvent lints unless necessary. Use `// ignore:` only with a clear comment.

# Security & secrets

- `lib/services/ai_service.dart` contains a literal API key — do not commit a replacement key in plaintext. If you must add keys during development, use environment variables or CI secrets and document how to inject them.

# Files to inspect when changing behavior

- Routing & app boot: `lib/main.dart`
- Global theme flag: `lib/state/app_state.dart`
- AI integration: `lib/services/ai_service.dart`
- Profile & preferences: `lib/screens/set_profile.dart`, `lib/screens/settings_screen.dart`
- Assets/platform config: `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/`

# Example: How to add a new screen

1. Create `lib/screens/my_new.dart`, export a Stateless/StatefulWidget.
2. Add route in `lib/main.dart` `onGenerateRoute` switch (use `MaterialPageRoute`).
3. If persistent settings required, save a `SharedPreferences` key and load it where needed.

# When in doubt

- Read `main.dart` first (boot + route map), then inspect the relevant screen under `lib/screens/` and any service in `lib/services/`.
- If an API key or secret is needed, ask for instructions on how to provide it via environment/CI rather than committing it.

---
If anything here is unclear or you'd like more examples (tests, CI commands, or a recommended secrets pattern), tell me which area to expand. 
