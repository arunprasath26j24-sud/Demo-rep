# Lexivo

Lexivo is an offline-friendly vocabulary learning app built with Flutter. It helps users browse words, read definitions and examples, search for vocabulary, practice words, and save items for later review.

## Features

- Browse words and open detailed word screens
- Search the vocabulary dataset
- Practice words
- Save words for later review
- Track practiced words locally
- Switch between light and dark themes
- Run on Android and web

Saved and practiced word IDs are stored on the device with `shared_preferences`.

## Project Structure

```text
Common-Template/
├── Source-Code/       # Flutter application
│   ├── assets/        # Vocabulary data and app assets
│   ├── lib/
│   │   ├── data/      # Word loading and local persistence
│   │   ├── models/    # Data models
│   │   ├── screens/   # Application screens
│   │   ├── state/     # Application state
│   │   ├── theme/     # Light and dark themes
│   │   └── widgets/   # Reusable UI components
│   └── test/          # Flutter tests
├── apk/               # Release APK and Android App Bundle artifacts
├── assets/            # Template-level assets
└── setup/             # Template and development setup files
```

## Requirements

- Flutter SDK (compatible with Dart SDK `^3.12.2`)
- Chrome for web development
- Android Studio and an Android SDK/emulator, or a connected Android device, for Android builds

## Getting Started

From the repository root:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

To run on Android:

```powershell
cd Source-Code
flutter run
```

## Development

Run static analysis:

```powershell
cd Source-Code
flutter analyze
```

Run tests:

```powershell
cd Source-Code
flutter test
```

## Android Release Build

Build an APK:

```powershell
cd Source-Code
flutter build apk --release
```

Build an Android App Bundle:

```powershell
cd Source-Code
flutter build appbundle --release
```

The repository also contains release artifacts in [apk](./apk/).

## Repository

The Git remote for this project is configured as `origin`.
