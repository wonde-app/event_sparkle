# event_sparkle
<<<<<<< HEAD

Flutter event discovery and ticket booking app (Firebase + Riverpod + GoRouter).

## Setup

### 1. Dependencies

```bash
flutter pub get
```

### 2. Environment (web / Windows / desktop)

Copy `.env.example` to `.env` and add your Firebase keys from the [Firebase Console](https://console.firebase.google.com/).

### 3. Android Firebase

1. In Firebase Console, add an Android app with package name `com.example.event_sparkle`.
2. Download `google-services.json` and replace `android/app/google-services.json` (see `google-services.json.example` for structure).
3. The Google Services Gradle plugin is already configured.

### 4. Run

```bash
flutter run
```

## Tests

```bash
flutter test
flutter analyze
```

## Notes

- **Android** initializes Firebase from `google-services.json` (not `.env`).
- **Web/desktop** use `.env` via `flutter_dotenv`.
- Replace placeholder `google-services.json` before production use.
=======
Event management Flutter app
>>>>>>> f9021605c58f0cfbb68ea22963e142989180bbaa
