# Sabi

Sabi is an offline-first voice-to-notes mobile app focused on one-tap capture:

Tap -> Speak -> Saved

## Important Clarification

Expo Go is for React Native apps. Sabi is built with Flutter, so you cannot run this project in Expo Go.

Use Flutter tools instead:

- Android device: flutter run
- iOS device: Xcode + Flutter on macOS

## Current Implementation Status

The current app includes a testable MVP prototype UI:

- Home screen with note cards
- One-tap recording flow UI
- Save transcript into notes list
- Edit note details
- Pin and delete notes
- Search notes
- Settings page with sync, language, and dark mode toggles

The app is currently in-memory only. Persistent local database and real offline speech recognition are next milestones.

## Tech Stack

- Flutter
- Dart

Planned additions:

- SQLite or Hive for local persistence
- Vosk for offline speech-to-text
- Optional OpenAI API for summaries/title generation

## Prerequisites

### 1. Flutter SDK

Install Flutter and ensure it is available in PATH.

If using Puro, a working Flutter binary is usually at:

C:\Users\<your-user>\.puro\envs\stable\flutter\bin

### 2. Android Toolchain

Install Android Studio and SDK components:

- Android SDK Platform
- Android SDK Platform-Tools
- Android SDK Build-Tools
- Android Emulator (optional)

Enable USB debugging on your Android phone.

### 3. Verify Tooling

Run:

flutter doctor

Resolve all Android warnings before testing on device.

## Run Locally

From project root:

1. Install dependencies

flutter pub get

2. List connected devices

flutter devices

3. Run on selected device

flutter run -d <device-id>

If Flutter is not in PATH yet on your machine, use the local helper script:

1. List devices

.\run_flutter.ps1 devices

2. Run app on phone

.\run_flutter.ps1 run -d <device-id>

## Test on Android Phone

1. On your phone:

- Enable Developer options
- Enable USB debugging

2. Connect phone via USB

3. Accept RSA debugging prompt on device

4. Confirm connection:

flutter devices

5. Launch app:

flutter run -d <device-id>

### Optional: Wireless Debugging

You can also use wireless debugging through ADB once the initial USB pairing is complete.

## Build Android Release

### Debug APK

flutter build apk --debug

Output:

build\app\outputs\flutter-apk\app-debug.apk

### Release AAB (for Play Store)

flutter build appbundle --release

Output:

build\app\outputs\bundle\release\app-release.aab

You must configure signing before publishing to Play Console.

## iOS Testing and Build

iOS builds require macOS and Xcode.

From a Mac:

1. flutter pub get
2. flutter build ios
3. Open ios/Runner.xcworkspace in Xcode
4. Configure signing and team
5. Archive and upload via Xcode Organizer

## Store Upload Summary

### Google Play

1. Create Play Console account (USD 25 one-time)
2. Prepare signed release AAB
3. Fill app content forms (Data Safety, rating, etc.)
4. Upload screenshots, icon, description, privacy policy URL
5. Submit production release

### Apple App Store

1. Enroll in Apple Developer Program (USD 99/year)
2. Create app in App Store Connect
3. Upload signed build from Xcode
4. Provide privacy details and screenshots
5. Submit for review

## Cost and Pricing Snapshot

### Mandatory publication fees

- Google Play: USD 25 one-time
- Apple Developer: USD 99/year

### Typical MVP development market value

- Lean freelancer: USD 4,000 to 12,000
- Small agency: USD 12,000 to 35,000

### Suggested monetization start

- Free basic tier
- Premium monthly: USD 2.99 to 4.99
- Premium yearly: USD 24.99 to 39.99

## Development Roadmap

### Next

1. Add local persistence layer (SQLite/Hive)
2. Integrate offline speech engine (Vosk)
3. Add robust state management and repositories
4. Add input validation and error handling
5. Add unit and widget tests for core flows

### Later

1. AI summaries and smart titles
2. Cloud sync
3. Export and advanced search

## Known Constraints

- No real STT integration yet
- Notes are not persisted between app restarts yet
- Premium and sync flows are placeholders

## Project Structure

- lib/main.dart: app UI and MVP prototype flows
- test/widget_test.dart: smoke widget test
- STORE_LAUNCH_PLAN.md: store release checklist
- APP_COST_ESTIMATE.md: budget and pricing guidance

## Troubleshooting

### flutter not recognized

Add Flutter bin directory to PATH, then open a new terminal.

### Android SDK not found

Set SDK path manually:

flutter config --android-sdk <path-to-android-sdk>

Then rerun:

flutter doctor
