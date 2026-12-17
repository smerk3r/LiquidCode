# LiquidCode

LiquidCode is an AI coding assistant for Windows and Android, built with Flutter and Dart. The interface uses a Windows 11-inspired Liquid Glass visual style.

## Features

- Glass-inspired responsive interface
- AI chat through an OpenAI-compatible Chat Completions API
- Configurable API endpoint, model, and API key
- Local settings persistence
- GitHub Actions workflows for Android APK and Windows builds
- Inno Setup installer script for Windows

## Requirements

- Flutter stable SDK
- Dart SDK included with Flutter
- For Windows installer packaging: Inno Setup 6

## Run locally

```bash
flutter pub get
flutter run
```

## Configure AI

Open Settings in the app and enter your OpenAI-compatible API URL, model, and API key. The key is stored locally using SharedPreferences and is not included in the repository.

## Build

```bash
flutter build apk --release
flutter build windows --release
```

The GitHub Actions workflow builds the Android APK and Windows application. The Windows installer script is in `installer/LiquidCode.iss`.

## Project status

This is an initial foundation: AI chat and settings are implemented as a starting point. A full IDE (project explorer, code editor, tabs, preview, project generation, and safe code execution) is planned for future development.
