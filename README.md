# Cortex

A Flutter application.

## Prerequisites

- Flutter SDK installed and on PATH
- Android Studio or Android SDK (for Android builds)
- Xcode (for iOS builds, macOS only)
- Java JDK compatible with your Android Gradle Plugin

Check your environment:

```bash
flutter doctor -v
```

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Run the app on a connected device or emulator:

```bash
flutter run
```

## Project Info

- Package name: `cortex`
- Description: "A new Flutter project."
- Android applicationId / namespace: `com.example.cortex`
- Version: `1.0.0+1` (from `pubspec.yaml`)

## Build

### Android

- Debug APK:

```bash
flutter build apk --debug
```

- Release APK:

```bash
flutter build apk --release
```

- App Bundle (Play Store):

```bash
flutter build appbundle --release
```

Signing: By default, release uses the debug keystore. To sign with your own keystore, create `android/key.properties` and update `android/app/build.gradle` signing configs.

### iOS (macOS only)

```bash
flutter build ios --release
```

Open the iOS project in Xcode for signing and distribution.

### Web

```bash
flutter build web
```

### Windows/macOS/Linux

```bash
flutter build windows
flutter build macos
flutter build linux
```

## Assets & Icons

This project includes an app icon configuration via `flutter_launcher_icons`.

Regenerate launcher icons after changing `assets/logo.png` or config in `pubspec.yaml`:

```bash
flutter pub run flutter_launcher_icons:main
```

## Common Tasks

- Analyze code:

```bash
flutter analyze
```

- Run tests:

```bash
flutter test
```

## Troubleshooting

- NDK malformed download error during Android build (e.g., `source.properties` missing):
  1. Delete the malformed NDK directory shown in the error (e.g., `C:\Users\<USER>\AppData\Local\Android\sdk\ndk\<version>`).
  2. Clean the project: `flutter clean`
  3. Rebuild: `flutter build apk --release`

- Toolchain version warnings (AGP/Kotlin):
  - If you see warnings like AGP 8.4.x or Kotlin 1.9.x will be dropped soon, update:
    - Android Gradle Plugin in `android/settings.gradle` (plugins block) or `android/build.gradle` (buildscript) to a supported version.
    - Kotlin Gradle Plugin similarly in the plugins block (id `org.jetbrains.kotlin.android`) or via `ext.kotlin_version` in `android/build.gradle`.
  - Temporarily bypass validation with:

```bash
flutter build apk --release --android-skip-build-dependency-validation
```

- Java 8 warnings:
  - You may see `source/target value 8 is obsolete`. Consider updating `compileOptions` and `kotlinOptions` to newer JVM targets when you update AGP.

## Folder Structure

- `lib/` Flutter/Dart source (entry: `lib/main.dart`)
- `assets/` app assets (e.g., `assets/logo.png`)
- `android/` Android project (Gradle)
- `ios/` iOS project (Xcode)

## Environment Variables

None required by default. Add your own `.env` solution if needed.

## Contributing

- Create a feature branch
- Submit a pull request with a clear description

## License

Add your license of choice (e.g., MIT) here.
