# TrackMaster Preview

## How to reproduce artifacts
1. `flutter pub get` — install dependencies
2. No `.env` or build artifacts needed; Firebase config is committed via `lib/config/firebase_options.dart`.

## How to run the server
```
flutter run -d web-server --web-port=5901 --web-hostname=127.0.0.1
```
This serves the Flutter web app on `http://127.0.0.1:5901`.
